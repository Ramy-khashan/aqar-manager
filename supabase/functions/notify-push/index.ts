import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

type NotificationRow = {
  id: string;
  user_id: string;
  title: string;
  body: string;
  type: string;
  related_entity_id: string | null;
};

Deno.serve(async (req) => {
  const payload = await req.json().catch(() => ({}));
  const record = (payload.record ?? payload) as NotificationRow;
  if (!record?.user_id || !record?.title) {
    return new Response(JSON.stringify({ skipped: true }), { status: 200 });
  }

  const supabase = createClient(
    Deno.env.get('SUPABASE_URL') ?? '',
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
  );

  const { data: profile } = await supabase
    .from('profiles')
    .select('fcm_token')
    .eq('id', record.user_id)
    .maybeSingle();

  const token = profile?.fcm_token as string | undefined;
  const serverKey = Deno.env.get('FCM_SERVER_KEY');
  if (!token || !serverKey) {
    return new Response(JSON.stringify({ delivered: false, reason: 'missing_token_or_key' }), {
      status: 200,
    });
  }

  const res = await fetch('https://fcm.googleapis.com/fcm/send', {
    method: 'POST',
    headers: {
      Authorization: `key=${serverKey}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      to: token,
      notification: { title: record.title, body: record.body },
      data: {
        type: record.type ?? '',
        relatedEntityId: record.related_entity_id ?? '',
        notificationId: record.id ?? '',
      },
    }),
  });

  return new Response(JSON.stringify({ delivered: res.ok, status: res.status }), {
    headers: { 'Content-Type': 'application/json' },
  });
});
