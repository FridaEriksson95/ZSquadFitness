// Prices are edited by the admin in the app; the numbers in index.html are
// only shown if this request fails.
(async () => {
  const url = 'https://firestore.googleapis.com/v1/projects/zsquadfitness/databases/(default)/documents/settings/prices';
  try {
    const res = await fetch(url);
    if (!res.ok) return;
    const fields = (await res.json()).fields || {};
    const num = (key) => Number(fields[key]?.integerValue);
    const values = {
      single: num('single'),
      tenCard: num('tenCard'),
      tenCardPerClass: Math.round(num('tenCard') / 10),
      membership: num('membership'),
      membershipTerms: fields.membershipTerms?.stringValue,
    };
    for (const el of document.querySelectorAll('[data-price]')) {
      const value = values[el.dataset.price];
      if (value !== undefined && value !== '' && !Number.isNaN(value)) {
        el.textContent = value;
      }
    }
  } catch (_) {
    // Keep the prices written in the page
  }
})();
