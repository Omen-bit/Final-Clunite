'use client'

import { useEffect, useRef } from 'react'

interface QrScannerProps {
  /** Called with the decoded text. The same code is not reported again for a few seconds. */
  onDecode: (text: string) => void
  onReady?: () => void
  onError?: (message: string) => void
}

// Only used on browsers without the built-in BarcodeDetector (e.g. Safari, Firefox). Version is pinned.
const HTML5_QRCODE_SRC = 'https://unpkg.com/html5-qrcode@2.3.8/html5-qrcode.min.js'
const REPEAT_WINDOW_MS = 3000

function loadHtml5Qrcode(): Promise<any> {
  const w = window as any
  if (w.Html5Qrcode) return Promise.resolve(w.Html5Qrcode)
  return new Promise((resolve, reject) => {
    const existing = document.getElementById('html5-qrcode-script') as HTMLScriptElement | null
    const script = existing || document.createElement('script')
    script.addEventListener('load', () => resolve(w.Html5Qrcode))
    script.addEventListener('error', () => reject(new Error('Couldn\'t load the scanner. Check your connection or use the code box below.')))
    if (!existing) {
      script.id = 'html5-qrcode-script'
      script.src = HTML5_QRCODE_SRC
      script.async = true
      document.body.appendChild(script)
    }
  })
}

/**
 * Camera QR scanner. Starts once when mounted and stops the camera when unmounted.
 * Uses the browser's built-in BarcodeDetector when available, otherwise a pinned html5-qrcode.
 * The callbacks can change between renders without restarting the camera.
 */
export function QrScanner({ onDecode, onReady, onError }: QrScannerProps) {
  const videoRef = useRef<HTMLVideoElement>(null)
  const regionId = useRef(`qr-region-${Math.random().toString(36).slice(2)}`)
  const modeRef = useRef<'native' | 'fallback' | null>(null)
  const callbacks = useRef({ onDecode, onReady, onError })
  callbacks.current = { onDecode, onReady, onError }

  useEffect(() => {
    let cancelled = false
    let stream: MediaStream | null = null
    let timer: ReturnType<typeof setInterval> | null = null
    let html5: any = null
    const seen = new Map<string, number>()

    const report = (text: string) => {
      const now = Date.now()
      const last = seen.get(text)
      if (last && now - last < REPEAT_WINDOW_MS) return
      seen.set(text, now)
      callbacks.current.onDecode(text)
    }

    const start = async () => {
      if (!navigator.mediaDevices?.getUserMedia) {
        callbacks.current.onError?.('This browser can\'t open the camera. Use the code box below.')
        return
      }

      const BD = (window as any).BarcodeDetector
      let native = false
      if (BD) {
        try {
          const formats: string[] = await BD.getSupportedFormats()
          native = formats.includes('qr_code')
        } catch {
          native = false
        }
      }

      if (native) {
        try {
          stream = await navigator.mediaDevices.getUserMedia({ video: { facingMode: { ideal: 'environment' } }, audio: false })
          if (cancelled) {
            stream.getTracks().forEach((t) => t.stop())
            return
          }
          const video = videoRef.current!
          video.srcObject = stream
          await video.play()
          modeRef.current = 'native'
          video.style.display = 'block'
          const detector = new BD({ formats: ['qr_code'] })
          timer = setInterval(async () => {
            if (video.readyState < 2) return
            try {
              const found = await detector.detect(video)
              if (found && found[0]?.rawValue) report(found[0].rawValue)
            } catch {
              /* a frame failed to decode; try the next one */
            }
          }, 250)
          callbacks.current.onReady?.()
          return
        } catch (e: any) {
          callbacks.current.onError?.(`Camera access error: ${e?.message || e}`)
          return
        }
      }

      try {
        const Html5Qrcode = await loadHtml5Qrcode()
        if (cancelled) return
        html5 = new Html5Qrcode(regionId.current)
        await html5.start(
          { facingMode: 'environment' },
          { fps: 10, qrbox: { width: 220, height: 220 } },
          (text: string) => report(text),
          () => {}
        )
        modeRef.current = 'fallback'
        callbacks.current.onReady?.()
      } catch (e: any) {
        callbacks.current.onError?.(e?.message?.includes('Permission') ? 'Camera permission was denied. Allow it, or use the code box below.' : `Camera access error: ${e?.message || e}`)
      }
    }

    start()

    return () => {
      cancelled = true
      if (timer) clearInterval(timer)
      stream?.getTracks().forEach((t) => t.stop())
      if (html5) {
        html5.stop().then(() => html5.clear()).catch(() => {})
      }
    }
  }, [])

  return (
    <div className="w-full h-full">
      <video ref={videoRef} playsInline muted className="w-full h-full object-cover" style={{ display: 'none' }} />
      <div id={regionId.current} className="w-full h-full" />
    </div>
  )
}
