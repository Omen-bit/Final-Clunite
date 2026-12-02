'use client'

import { useCallback, useEffect, useState } from 'react'
import { BadgeCheck, Check, Loader2, ShieldAlert, X } from 'lucide-react'
import { toast } from 'sonner'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import { Card } from '@/components/ui/card'
import { Input } from '@/components/ui/input'

type Claim = {
  id: string
  role_title: string | null
  official_email: string | null
  proof: string
  created_at: string
  club: { id: string; name: string; college: string; category: string } | null
  claimant: { id: string; full_name: string; email: string; college: string; branch: string | null } | null
}

export default function AdminClaimsPage() {
  const [claims, setClaims] = useState<Claim[]>([])
  const [loading, setLoading] = useState(true)
  const [forbidden, setForbidden] = useState(false)
  const [busyId, setBusyId] = useState<string | null>(null)
  const [notes, setNotes] = useState<Record<string, string>>({})

  const load = useCallback(async () => {
    setLoading(true)
    try {
      const res = await fetch('/api/club-claims?scope=pending')
      if (res.status === 403 || res.status === 401) {
        setForbidden(true)
        return
      }
      const data = await res.json()
      setClaims(data.claims || [])
    } catch {
      toast.error('Couldn\'t load claims.')
    } finally {
      setLoading(false)
    }
  }, [])

  useEffect(() => {
    load()
  }, [load])

  const review = async (id: string, action: 'approve' | 'reject') => {
    setBusyId(id)
    try {
      const res = await fetch(`/api/club-claims/${id}`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ action, note: notes[id] || '' }),
      })
      const data = await res.json().catch(() => ({}))
      if (!res.ok) {
        toast.error(data.error || 'Couldn\'t save your decision.')
        return
      }
      toast.success(action === 'approve' ? 'Claim approved. They are now the club admin.' : 'Claim declined.')
      setClaims((prev) => prev.filter((c) => c.id !== id))
    } finally {
      setBusyId(null)
    }
  }

  if (loading) {
    return (
      <div className="flex justify-center py-20">
        <Loader2 className="h-6 w-6 animate-spin text-slate-400" />
      </div>
    )
  }

  if (forbidden) {
    return (
      <Card className="max-w-md mx-auto mt-16 p-8 text-center space-y-2 rounded-2xl">
        <ShieldAlert className="h-8 w-8 text-slate-400 mx-auto" />
        <h1 className="text-base font-bold text-slate-900">Admins only</h1>
        <p className="text-xs text-slate-500">Only platform admins can review club claims.</p>
      </Card>
    )
  }

  return (
    <div className="max-w-3xl mx-auto space-y-5 pb-12">
      <div>
        <h1 className="text-2xl font-extrabold text-slate-900 tracking-tight">Club claims</h1>
        <p className="text-xs text-slate-500 font-medium">Approving a claim makes the person the club's admin and owner.</p>
      </div>

      {claims.length === 0 ? (
        <Card className="p-10 text-center rounded-2xl space-y-1">
          <BadgeCheck className="h-8 w-8 text-emerald-500 mx-auto" />
          <h2 className="text-sm font-bold text-slate-900">No pending claims</h2>
          <p className="text-xs text-slate-500">New requests appear here.</p>
        </Card>
      ) : (
        claims.map((c) => (
          <Card key={c.id} className="p-5 rounded-2xl space-y-3">
            <div className="flex items-start justify-between gap-3 flex-wrap">
              <div>
                <h2 className="font-bold text-slate-900">{c.club?.name || 'Unknown club'}</h2>
                <p className="text-xs text-slate-500">{c.club?.college}</p>
              </div>
              <Badge className="bg-amber-50 text-amber-700 border-amber-200 text-[10px] font-bold">Pending</Badge>
            </div>

            <div className="text-xs text-slate-600 space-y-1 bg-slate-50 rounded-xl p-3 border border-slate-100">
              <p><span className="font-semibold text-slate-800">{c.claimant?.full_name || 'Unknown user'}</span> · {c.claimant?.email}</p>
              <p>{c.claimant?.college}{c.claimant?.branch ? ` · ${c.claimant.branch}` : ''}</p>
              {c.role_title && <p>Role: {c.role_title}</p>}
              {c.official_email && <p>Official club email: {c.official_email}</p>}
              <p className="pt-1 whitespace-pre-wrap text-slate-700">{c.proof}</p>
            </div>

            <div className="flex items-center gap-2 flex-wrap">
              <Input
                className="flex-1 min-w-[200px] h-9 text-xs"
                placeholder="Note to the claimant (optional)"
                value={notes[c.id] || ''}
                onChange={(e) => setNotes((p) => ({ ...p, [c.id]: e.target.value }))}
                maxLength={500}
              />
              <Button size="sm" variant="outline" disabled={busyId === c.id} onClick={() => review(c.id, 'reject')} className="rounded-xl text-xs font-bold">
                <X className="h-3.5 w-3.5 mr-1" /> Decline
              </Button>
              <Button size="sm" disabled={busyId === c.id} onClick={() => review(c.id, 'approve')} className="bg-slate-900 hover:bg-slate-800 text-white rounded-xl text-xs font-bold">
                {busyId === c.id ? <Loader2 className="h-3.5 w-3.5 mr-1 animate-spin" /> : <Check className="h-3.5 w-3.5 mr-1" />}
                Approve
              </Button>
            </div>
          </Card>
        ))
      )}
    </div>
  )
}
