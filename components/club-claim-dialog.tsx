'use client'

import { useEffect, useState } from 'react'
import { BadgeCheck, Loader2 } from 'lucide-react'
import { toast } from 'sonner'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Textarea } from '@/components/ui/textarea'
import { Label } from '@/components/ui/label'
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from '@/components/ui/dialog'

interface ClubClaimDialogProps {
  clubId: string
  clubName: string
  /** Visible trigger; defaults to a small outline button. */
  trigger?: React.ReactNode
}

type MyClaim = { id: string; club_id: string; status: 'pending' | 'approved' | 'rejected'; review_note?: string | null }

export function ClubClaimDialog({ clubId, clubName, trigger }: ClubClaimDialogProps) {
  const [open, setOpen] = useState(false)
  const [proof, setProof] = useState('')
  const [roleTitle, setRoleTitle] = useState('')
  const [officialEmail, setOfficialEmail] = useState('')
  const [submitting, setSubmitting] = useState(false)
  const [error, setError] = useState('')
  const [existing, setExisting] = useState<MyClaim | null>(null)
  const [loadingClaims, setLoadingClaims] = useState(false)

  useEffect(() => {
    if (!open) return
    setLoadingClaims(true)
    fetch('/api/club-claims?scope=mine')
      .then((r) => (r.ok ? r.json() : { claims: [] }))
      .then((d) => {
        const mine: MyClaim[] = (d.claims || []).filter((c: MyClaim) => c.club_id === clubId)
        setExisting(mine.find((c) => c.status === 'pending') || mine[0] || null)
      })
      .catch(() => setExisting(null))
      .finally(() => setLoadingClaims(false))
  }, [open, clubId])

  const submit = async () => {
    setError('')
    if (proof.trim().length < 20) {
      setError('Tell us how you\'re connected to the club (at least 20 characters).')
      return
    }
    setSubmitting(true)
    try {
      const res = await fetch('/api/club-claims', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ clubId, proof, roleTitle, officialEmail }),
      })
      const data = await res.json().catch(() => ({}))
      if (!res.ok) {
        setError(data.error || 'Couldn\'t submit your claim. Try again.')
        return
      }
      toast.success('Claim submitted. An admin will review it.')
      setExisting({ id: data.claim?.id, club_id: clubId, status: 'pending' })
      setProof('')
    } catch {
      setError('Couldn\'t reach the server. Try again.')
    } finally {
      setSubmitting(false)
    }
  }

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>
        {trigger || (
          <Button variant="outline" size="sm" className="rounded-xl text-xs font-bold">
            <BadgeCheck className="h-3.5 w-3.5 mr-1" />
            Claim club
          </Button>
        )}
      </DialogTrigger>
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle>Claim {clubName}</DialogTitle>
          <DialogDescription>
            Run this club? Tell us how you're connected. An admin reviews every claim before you get organizer access.
          </DialogDescription>
        </DialogHeader>

        {loadingClaims ? (
          <div className="flex justify-center py-6">
            <Loader2 className="h-5 w-5 animate-spin text-slate-400" />
          </div>
        ) : existing?.status === 'pending' ? (
          <p className="text-sm text-slate-600 py-2">
            Your claim is pending review. You'll get organizer access here once an admin approves it.
          </p>
        ) : existing?.status === 'approved' ? (
          <p className="text-sm text-emerald-700 py-2">You're an organizer of this club.</p>
        ) : (
          <div className="space-y-3">
            {existing?.status === 'rejected' && (
              <p className="text-xs text-rose-700 bg-rose-50 border border-rose-200 rounded-lg p-2">
                Your last claim was declined{existing.review_note ? `: ${existing.review_note}` : '.'} You can submit a new one.
              </p>
            )}
            <div className="space-y-1.5">
              <Label htmlFor="claim-role" className="text-xs font-semibold">Your role in the club</Label>
              <Input id="claim-role" value={roleTitle} onChange={(e) => setRoleTitle(e.target.value)} placeholder="President, secretary, faculty coordinator" maxLength={100} />
            </div>
            <div className="space-y-1.5">
              <Label htmlFor="claim-email" className="text-xs font-semibold">Official club email (optional)</Label>
              <Input id="claim-email" type="email" value={officialEmail} onChange={(e) => setOfficialEmail(e.target.value)} placeholder="club@yourcollege.edu.in" />
            </div>
            <div className="space-y-1.5">
              <Label htmlFor="claim-proof" className="text-xs font-semibold">How can we confirm this?</Label>
              <Textarea id="claim-proof" rows={4} value={proof} onChange={(e) => setProof(e.target.value)} maxLength={1000} placeholder="Faculty in charge's name and phone, a link to the club's Instagram or LinkedIn page, or your college ID details." />
            </div>
            {error && <p className="text-xs text-rose-600">{error}</p>}
          </div>
        )}

        {!loadingClaims && (!existing || existing.status === 'rejected') && (
          <DialogFooter>
            <Button onClick={submit} disabled={submitting} className="bg-slate-900 hover:bg-slate-800 text-white rounded-xl text-xs font-bold">
              {submitting ? <Loader2 className="h-3.5 w-3.5 mr-1 animate-spin" /> : null}
              Submit claim
            </Button>
          </DialogFooter>
        )}
      </DialogContent>
    </Dialog>
  )
}
