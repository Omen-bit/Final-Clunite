import { createClient } from '@supabase/supabase-js';

import fs from 'fs';
import path from 'path';

// Try loading from .env.local if not already in process.env
const envLocalPath = path.resolve(process.cwd(), '.env.local');
if (fs.existsSync(envLocalPath)) {
  const envContent = fs.readFileSync(envLocalPath, 'utf8');
  for (const line of envContent.split('\n')) {
    const trimmed = line.trim();
    if (trimmed && !trimmed.startsWith('#') && trimmed.includes('=')) {
      const [k, ...v] = trimmed.split('=');
      if (k && !process.env[k.trim()]) {
        process.env[k.trim()] = v.join('=').trim();
      }
    }
  }
}

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL || process.env.SUPABASE_URL;
const serviceKey = process.env.SUPABASE_SERVICE_ROLE_KEY;

if (!supabaseUrl || !serviceKey) {
  console.error('Missing NEXT_PUBLIC_SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY');
  process.exit(1);
}

const supabase = createClient(supabaseUrl, serviceKey);

async function backfillClubOwners() {
  console.log('--- SYNCING CLUB CREATORS INTO CLUB_MEMBERSHIPS ---');
  
  // 1. Get all clubs with created_by
  const { data: clubs, error: clubsError } = await supabase
    .from('clubs')
    .select('id, name, created_by');

  if (clubsError) {
    console.error('Error fetching clubs:', clubsError);
    return;
  }

  console.log(`Found ${clubs.length} clubs to check.`);

  // 2. Get all existing memberships
  const { data: memberships, error: memError } = await supabase
    .from('club_memberships')
    .select('user_id, club_id, role, is_owner');

  if (memError) {
    console.error('Error fetching memberships:', memError);
    return;
  }

  const existingMap = new Set(
    (memberships || []).map(m => `${m.user_id}:${m.club_id}`)
  );

  let addedCount = 0;

  for (const club of clubs) {
    if (!club.created_by) continue;

    const key = `${club.created_by}:${club.id}`;
    if (!existingMap.has(key)) {
      console.log(`Adding missing owner membership for club: ${club.name} (User: ${club.created_by})`);
      const { error: insertError } = await supabase
        .from('club_memberships')
        .insert({
          user_id: club.created_by,
          club_id: club.id,
          role: 'admin',
          is_owner: true,
          verified_via_pin: true,
        });

      if (insertError) {
        console.error(`Failed to insert membership for ${club.name}:`, insertError);
      } else {
        addedCount++;
        console.log(`Successfully added admin membership for ${club.name}`);
      }
    } else {
      // Check if is_owner is true
      const existing = (memberships || []).find(m => m.user_id === club.created_by && m.club_id === club.id);
      if (existing && (!existing.is_owner || existing.role !== 'admin')) {
        console.log(`Upgrading membership to admin/owner for club: ${club.name}`);
        await supabase
          .from('club_memberships')
          .update({ role: 'admin', is_owner: true })
          .eq('user_id', club.created_by)
          .eq('club_id', club.id);
      }
    }

    // Ensure user has 'organizer' role in users table
    await supabase
      .from('users')
      .update({ role: 'organizer' })
      .eq('id', club.created_by);
  }

  console.log(`--- FINISHED: Added ${addedCount} missing owner memberships ---`);
}

backfillClubOwners();
