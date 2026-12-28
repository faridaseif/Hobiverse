// Confirms an email address, but only after the person presses the button:
// mail scanners open links by themselves, and that would use the link up.
//
// The one-time code is after the # in the address, so it is never sent to the
// server that hosts this page. It goes to Supabase and nowhere else.
(function () {
  'use strict';

  const TEXTS = {
    en: {
      other: 'العربية',
      ready: ['Confirm your email', 'One tap and your Hobiverse account is ready.'],
      button: 'Confirm my email',
      working: ['Confirming…', 'This takes a moment.'],
      done: ['Your email is confirmed', 'Go back to Hobiverse and log in with your email and password.'],
      expired: ['This link no longer works', 'It is too old, or it was already used. If you confirmed before, just log in. If not, choose “Send a new link” in Hobiverse and open the newest email.'],
      missing: ['This link is incomplete', 'Open the button in the email again, or copy the whole link.'],
      busy: ['Too many tries', 'Wait a few minutes, then press the button again.'],
      failed: ['Something went wrong', 'Check your internet connection and press the button again.'],
      open: 'Open Hobiverse',
      hint: 'On a computer, go back to the tab where Hobiverse is open.',
    },
    ar: {
      other: 'English',
      ready: ['أكّد إيميلك', 'دوسة واحدة وحسابك على Hobiverse يبقى جاهز.'],
      button: 'أكّد إيميلي',
      working: ['بنأكد…', 'ثواني وخلاص.'],
      done: ['إيميلك اتأكد', 'ارجع لـ Hobiverse وسجّل دخول بإيميلك وكلمة السر.'],
      expired: ['اللينك ده مبقاش شغال', 'يا إما قديم يا إما اتستخدم قبل كده. لو كنت أكدت إيميلك، سجّل دخول عادي. لو لأ، اختار «ابعت لينك جديد» في Hobiverse وافتح أحدث إيميل.'],
      missing: ['اللينك ده ناقص', 'دوس على الزرار اللي في الإيميل تاني، أو انسخ اللينك كله.'],
      busy: ['محاولات كتير', 'استنى كام دقيقة ودوس على الزرار تاني.'],
      failed: ['حصلت مشكلة', 'اتأكد من الإنترنت ودوس على الزرار تاني.'],
      open: 'افتح Hobiverse',
      hint: 'لو على كمبيوتر، ارجع للتاب اللي مفتوح فيه Hobiverse.',
    },
  };

  const byId = (id) => document.getElementById(id);
  const config = window.HOBIVERSE_CONFIG || {};
  const code = new URLSearchParams(location.hash.slice(1)).get('token_hash') || '';
  let language = navigator.language.toLowerCase().startsWith('ar') ? 'ar' : 'en';
  let state = 'missing';
  if (location.hash === '#done') state = 'done';
  if (/^[\w-]{16,200}$/.test(code)) state = 'ready';

  // Draws the current state in the current language.
  function show() {
    const texts = TEXTS[language];
    const canConfirm = ['ready', 'working', 'busy', 'failed'].includes(state);
    const isOver = state === 'done' || state === 'expired';
    document.documentElement.lang = language;
    document.documentElement.dir = language === 'ar' ? 'rtl' : 'ltr';
    byId('title').textContent = texts[state][0];
    byId('message').textContent = texts[state][1];
    byId('confirm').textContent = texts.button;
    byId('confirm').hidden = !canConfirm;
    byId('confirm').disabled = state === 'working';
    byId('open').textContent = texts.open;
    byId('open').href = 'com.hobiverse.hobiverse://confirm'; // no tokens in it
    byId('open').hidden = !isOver;
    byId('hint').textContent = texts.hint;
    byId('hint').hidden = !isOver;
    byId('language').textContent = texts.other;
  }

  // Sends one request to Supabase Auth.
  function ask(path, body, token) {
    const headers = { apikey: config.key, 'Content-Type': 'application/json' };
    if (token) headers.Authorization = 'Bearer ' + token;
    return fetch(config.url + '/auth/v1/' + path, {
      method: 'POST',
      headers,
      body: JSON.stringify(body),
      credentials: 'omit',
      referrerPolicy: 'no-referrer',
    });
  }

  // Confirms the email. Supabase answers with a sign-in, which isn't kept:
  // it is ended right away and the person logs in inside the app.
  async function confirm() {
    if (state === 'working') return;
    state = 'working';
    show();
    try {
      const answer = await ask('verify', { type: 'email', token_hash: code });
      if (answer.ok) {
        const session = await answer.json().catch(() => ({}));
        state = 'done';
        history.replaceState(null, '', '#done'); // the code leaves the history
        if (session.access_token) {
          ask('logout?scope=local', {}, session.access_token).catch(() => {});
        }
      } else if (answer.status === 429) {
        state = 'busy';
      } else {
        state = answer.status >= 500 ? 'failed' : 'expired';
      }
    } catch (_) {
      state = 'failed';
    }
    show();
  }

  byId('confirm').addEventListener('click', confirm);
  byId('language').addEventListener('click', () => {
    language = language === 'ar' ? 'en' : 'ar';
    show();
  });
  show();
})();
