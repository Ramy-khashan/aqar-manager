import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { SignJWT, importPKCS8 } from 'https://esm.sh/jose@5.9.6';

type NotificationRow = {
  id: string;
  user_id: string;
  title: string;
  body: string;
  type: string;
  related_entity_id: string | null;
};

type ServiceAccount = {
  client_email: string;
  private_key: string;
  project_id?: string;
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
  if (!token) {
    return new Response(JSON.stringify({ delivered: false, reason: 'missing_token' }), {
      status: 200,
    });
  }

  const data = {
    type: record.type ?? '',
    relatedEntityId: record.related_entity_id ?? '',
    notificationId: record.id ?? '',
  };

  const serviceAccount = parseServiceAccount();
  if (serviceAccount) {
    const projectId =
      Deno.env.get('FIREBASE_PROJECT_ID') ??
      serviceAccount.project_id ??
      'aqar-manager-8bbb4';
    const result = await sendHttpV1(serviceAccount, projectId, token, record, data);
    return json(result);
  }

  const serverKey = Deno.env.get('FCM_SERVER_KEY');
  if (!serverKey) {
    return json({ delivered: false, reason: 'missing_firebase_credentials' });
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
      data,
      android: { priority: 'high' },
    }),
  });

  return json({ delivered: res.ok, status: res.status, body: await res.text() });
});

function parseServiceAccount(): ServiceAccount | null {
  const raw = Deno.env.get('FIREBASE_SERVICE_ACCOUNT');
  if (!raw) return null;
  try {
    const parsed = JSON.parse(raw) as ServiceAccount;
    if (!parsed.client_email || !parsed.private_key) return null;
    return parsed;
  } catch {
    return null;
  }
}

async function sendHttpV1(
  account: ServiceAccount,
  projectId: string,
  token: string,
  record: NotificationRow,
  data: Record<string, string>,
) {
  const accessToken = await googleAccessToken(account);
  const res = await fetch(
    `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`,
    {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${accessToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        message: {
          token,
          notification: { title: record.title, body: record.body },
          data,
          android: {
            priority: 'HIGH',
            notification: { channel_id: 'aqar_main_channel' },
          },
          apns: {
            payload: { aps: { sound: 'default', badge: 1 } },
          },
        },
      }),
    },
  );
  return { delivered: res.ok, status: res.status, body: await res.text() };
}

async function googleAccessToken(account: ServiceAccount): Promise<string> {
  const key = await importPKCS8(account.private_key.replace(/\\n/g, '\n'), 'RS256');
  const jwt = await new SignJWT({
    scope: 'https://www.googleapis.com/auth/firebase.messaging',
  })
    .setProtectedHeader({ alg: 'RS256', typ: 'JWT' })
    .setIssuer(account.client_email)
    .setSubject(account.client_email)
    .setAudience('https://oauth2.googleapis.com/token')
    .setIssuedAt()
    .setExpirationTime('1h')
    .sign(key);

  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: jwt,
    }),
  });
  const jsonBody = await res.json();
  if (!res.ok || !jsonBody.access_token) {
    throw new Error(`oauth failed ${res.status} ${JSON.stringify(jsonBody)}`);
  }
  return jsonBody.access_token as string;
}

function json(body: unknown) {
  return new Response(JSON.stringify(body), {
    headers: { 'Content-Type': 'application/json' },
  });
}
