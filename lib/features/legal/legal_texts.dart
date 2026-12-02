/// Isi Terms of Service dan Privacy Policy SisaRasa.
///
/// Catatan: ini draf untuk proyek perkuliahan. Sebelum aplikasi dirilis ke publik,
/// sebaiknya ditinjau oleh ahli hukum dan disesuaikan dengan badan usaha yang sebenarnya.
const legalLastUpdated = '23 November 2026';
const legalContactEmail = 'support@sisarasa.id';

class LegalSection {
  final String title;
  final String body;
  const LegalSection(this.title, this.body);
}

const termsSections = [
  LegalSection(
    '1. About SisaRasa',
    "SisaRasa is a marketplace that connects people with restaurants, cafes, bakeries and other food businesses (\"vendors\") that sell surplus food at a discount before it goes to waste. SisaRasa is not the seller or preparer of the food. Vendors are responsible for the food they list.",
  ),
  LegalSection(
    '2. Your account',
    "You must provide accurate information and keep your login details secret. You are responsible for activity on your account. You need a verified phone number to place orders. Each person may hold one account. If you are under 18, use SisaRasa only with the consent of a parent or guardian.",
  ),
  LegalSection(
    '3. Ordering and pickup',
    "Packages are described as accurately as possible, but the exact contents may vary because they depend on what is left over. Stock is limited and available on a first-come basis. After you pay, show your order QR code or order code to the vendor during the pickup window. A package can no longer be ordered once its pickup window has ended. An order that is not collected before the window ends expires and is not refundable.",
  ),
  LegalSection(
    '4. Cancellations and refunds',
    "You can cancel a paid order within 10 minutes of payment, and the amount is refunded to your original payment method. If a vendor rejects or cannot fulfil your order, you are refunded in full. If something is wrong with an order (for example missing items or a food quality problem), use \"Report a problem\" on the order within 24 hours so we can review it.",
  ),
  LegalSection(
    '5. Payments and fees',
    "Prices are shown in Indonesian Rupiah. Always pay inside the app. Never send money to a vendor directly, and report any vendor who asks you to. Vendors pay SisaRasa a platform fee of 10% of each completed sale. There is no listing fee.",
  ),
  LegalSection(
    '6. Rules for vendors',
    "To sell on SisaRasa a vendor must pass identity and business verification, including a KTP with a live selfie, a business registration number (NIB), a storefront photo, and a bank account in the vendor's own name. Vendors must keep information accurate, must not make halal or dietary claims they cannot support, and are responsible for food safety, hygiene and allergen information. Vendors may not order from or review their own store. Payment for an order is released after pickup is confirmed. If a customer does not collect an order in time, the vendor is still paid for it. Vendors may withdraw their balance once it reaches the minimum withdrawal amount shown in the app. Stores that break these rules may be suspended or removed.",
  ),
  LegalSection(
    '7. Reviews and content',
    "Reviews must be honest and based on your own experience. Fake, paid, self-written or abusive reviews are not allowed. By posting a review or photo you allow SisaRasa to display it in the app. We may remove content that breaks these terms.",
  ),
  LegalSection(
    '8. Acceptable use',
    "Do not use SisaRasa to commit fraud, create fake stores or orders, harass others, interfere with the service, copy data in bulk, or avoid paying through the app. We may investigate suspicious activity and share relevant information with the authorities where the law requires.",
  ),
  LegalSection(
    '9. Food safety',
    "Surplus food is meant to be eaten soon after pickup. Check the package for allergens and store it properly. Vendors are responsible for the safety and quality of the food they sell. If you believe food was unsafe, report it in the app immediately.",
  ),
  LegalSection(
    '10. Suspension and deleting your account',
    "We may suspend or close accounts that break these terms. You can delete your account at any time from Account > Delete account, once you have no orders waiting for pickup and, for vendors, no withdrawable balance or active orders.",
  ),
  LegalSection(
    '11. Disclaimers and liability',
    "SisaRasa is provided \"as is\". To the extent permitted by law, we are not liable for the quality, safety or legality of food sold by vendors, or for indirect or consequential losses. Nothing in these terms limits rights you have under Indonesian consumer protection law.",
  ),
  LegalSection(
    '12. Changes to these terms',
    "We may update these terms from time to time. If a change is important, we will tell you in the app. Continuing to use SisaRasa after a change means you accept the new terms.",
  ),
  LegalSection(
    '13. Governing law',
    "These terms are governed by the laws of the Republic of Indonesia.",
  ),
  LegalSection(
    '14. Contact',
    "Questions about these terms? Email $legalContactEmail.",
  ),
];

const privacySections = [
  LegalSection(
    '1. Who we are',
    "SisaRasa (\"we\") runs the SisaRasa app. This policy explains what personal data we collect, why, and the choices you have. You can reach us at $legalContactEmail.",
  ),
  LegalSection(
    '2. Data we collect',
    "Account data: your name, email address and phone number.\n\nOrder data: the orders you place, their status and payment method (we do not store card numbers; payments are handled by payment providers).\n\nLocation: your approximate or precise location, only if you allow it, to show nearby stores and distances.\n\nSaved addresses, favorites, preferences, reviews and reports you submit.\n\nDevice data needed to show notifications and keep the app working.\n\nVendors only: your name as on your KTP, NIK, a photo of your KTP, a selfie holding your KTP, business details (NIB, NPWP, food permit, halal certificate number), storefront and package photos, and bank account details for payouts.",
  ),
  LegalSection(
    '3. How we use your data',
    "To create and manage your account, process orders and pickups, show stores near you, send order updates and pickup reminders, prevent fraud and fake stores, verify vendors, pay vendors, provide support, improve the app, and meet legal obligations.",
  ),
  LegalSection(
    '4. Legal basis',
    "We process personal data based on your consent, to perform our agreement with you, to comply with legal obligations, and for our legitimate interests such as security and fraud prevention, in line with Indonesia's Personal Data Protection Law (Law No. 27 of 2022).",
  ),
  LegalSection(
    '5. Who sees your data',
    "Vendors see only what they need to prepare and hand over your order, such as your first name and what you ordered. We share data with payment providers, and with verification partners such as banks or government services when verifying vendors. We may disclose data to authorities when the law requires. We do not sell your personal data.",
  ),
  LegalSection(
    '6. Vendor identity data',
    "Identity and bank details are used only to verify vendors and pay them. They are never shown to customers, are masked inside the app (for example NIK 3578********0001), and access is restricted to the people who need it for verification and payouts.",
  ),
  LegalSection(
    '7. Location',
    "Location is used only while you use features that need it, such as the map and distances. You can turn location off in your phone settings at any time and still use SisaRasa with a saved address.",
  ),
  LegalSection(
    '8. Notifications',
    "Pickup reminders are scheduled on your device. You can turn each kind of notification on or off in Account > Notifications.",
  ),
  LegalSection(
    '9. How long we keep data',
    "We keep your data while your account is active. When you delete your account, we remove or anonymize your personal data, except records we must keep by law, such as financial transaction records, which are kept only as long as required.",
  ),
  LegalSection(
    '10. Security',
    "We use technical and organizational measures to protect your data, such as access controls and encryption in transit. No system is perfectly secure, so please keep your login details safe.",
  ),
  LegalSection(
    '11. Your rights',
    "You can access and correct your information in Account > Edit profile, get a copy of your data with Account > Export my data, withdraw your consent (for example turn off location), and delete your account with Account > Delete account. You can also contact us to exercise your rights or make a complaint.",
  ),
  LegalSection(
    '12. Children',
    "SisaRasa is not meant for children under 18 acting alone. Minors should use the app only with a parent or guardian's consent.",
  ),
  LegalSection(
    '13. Changes to this policy',
    "We may update this policy. If a change is important, we will tell you in the app.",
  ),
  LegalSection(
    '14. Contact',
    "Privacy questions or requests? Email $legalContactEmail.",
  ),
];
