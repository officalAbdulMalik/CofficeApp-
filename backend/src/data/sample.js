// Sample data for Ember Coffee Co. (INSTRUCTIONS.md §11 seed), matching the
// Flutter app's sample menu and branches. Replaced by the database in Phase 2.
// Money is integer minor units (ADR-012). Ingredient costs are per 1000 units.

export const OPEN_HOURS_PER_DAY = 14; // 07:00–21:00

export const branches = [
  {
    id: 1,
    name: 'Ember',
    area: 'Saddar',
    address: '14 Abdullah Haroon Rd, Saddar, Karachi',
    hours: [
      { days: 'Mon–Fri', time: '7:00 – 21:00' },
      { days: 'Sat–Sun', time: '8:00 – 22:00' },
    ],
    isOpen: true,
    waitMinutes: 6,
    orderingMode: 'on',
    mapUrl: 'https://maps.google.com/?q=Saddar+Karachi',
    salesScale: 1,
  },
  {
    id: 2,
    name: 'Ember',
    area: 'University Rd',
    address: '221 University Rd, Gulshan-e-Iqbal, Karachi',
    hours: [
      { days: 'Mon–Fri', time: '7:30 – 21:00' },
      { days: 'Sat–Sun', time: '9:00 – 22:00' },
    ],
    isOpen: true,
    waitMinutes: 9,
    orderingMode: 'busy',
    mapUrl: 'https://maps.google.com/?q=University+Road+Karachi',
    salesScale: 0.72,
  },
];

export const categories = [
  { id: 'coffee', name: 'Coffee' },
  { id: 'iced', name: 'Iced' },
  { id: 'tea', name: 'Tea' },
  { id: 'bakery', name: 'Bakery' },
];

export const suppliers = new Map([
  ['roaster', { id: 'roaster', name: 'Bean There Roasters', whatsapp: '+92 300 0000001' }],
  ['dairy', { id: 'dairy', name: 'Fresh Dairy Co.', whatsapp: '+92 300 0000002' }],
  ['pack', { id: 'pack', name: 'PackPro Supplies', whatsapp: '+92 300 0000003' }],
  ['syrup', { id: 'syrup', name: 'Sweet Syrups', whatsapp: '+92 300 0000004' }],
  ['bakery', { id: 'bakery', name: 'Morning Bakery', whatsapp: '+92 300 0000005' }],
]);

export const ingredients = new Map(
  [
    { id: 'beans', name: 'Espresso beans', unit: 'g', costPer1000: 3900, supplierId: 'roaster' },
    { id: 'milk', name: 'Whole milk', unit: 'ml', costPer1000: 200, supplierId: 'dairy' },
    { id: 'oat', name: 'Oat milk', unit: 'ml', costPer1000: 400, supplierId: 'dairy' },
    { id: 'condensed', name: 'Condensed milk', unit: 'ml', costPer1000: 1000, supplierId: 'dairy' },
    { id: 'cup', name: 'Cups 12 oz', unit: 'pc', costPer1000: 12000, supplierId: 'pack' },
    { id: 'lid', name: 'Lids', unit: 'pc', costPer1000: 3000, supplierId: 'pack' },
    { id: 'caramel', name: 'Caramel syrup', unit: 'ml', costPer1000: 900, supplierId: 'syrup' },
    { id: 'chocolate', name: 'Chocolate sauce', unit: 'ml', costPer1000: 1200, supplierId: 'syrup' },
    { id: 'almond', name: 'Almond syrup', unit: 'ml', costPer1000: 1100, supplierId: 'syrup' },
    { id: 'hazelnut', name: 'Hazelnut syrup', unit: 'ml', costPer1000: 1000, supplierId: 'syrup' },
    { id: 'matcha', name: 'Matcha powder', unit: 'g', costPer1000: 12500, supplierId: 'syrup' },
    { id: 'chai', name: 'Chai concentrate', unit: 'ml', costPer1000: 500, supplierId: 'syrup' },
    { id: 'coldbrew', name: 'Cold brew concentrate', unit: 'ml', costPer1000: 800, supplierId: 'roaster' },
    { id: 'ice', name: 'Ice', unit: 'g', costPer1000: 60, supplierId: 'pack' },
    { id: 'croissant', name: 'Pistachio croissants', unit: 'pc', costPer1000: 150000, supplierId: 'bakery' },
    { id: 'bread', name: 'Banana bread slices', unit: 'pc', costPer1000: 90000, supplierId: 'bakery' },
  ].map((i) => [i.id, i]),
);

const hotCup = [
  { ingredientId: 'cup', qty: 1 },
  { ingredientId: 'lid', qty: 1 },
];
const icedCup = [...hotCup, { ingredientId: 'ice', qty: 150 }];
const shot = { ingredientId: 'beans', qty: 18 };

export const menuItems = [
  {
    id: 1, categoryId: 'coffee', name: 'Spanish Latte', description: 'Sweet, creamy · most ordered',
    price: 480, prepSeconds: 90, targetMarginBp: 7000, popular: true,
    recipe: [shot, { ingredientId: 'milk', qty: 150 }, { ingredientId: 'condensed', qty: 30 }, ...hotCup],
  },
  {
    id: 2, categoryId: 'coffee', name: 'Flat White', description: 'Strong and smooth',
    price: 440, prepSeconds: 80, targetMarginBp: 7000,
    recipe: [shot, { ingredientId: 'milk', qty: 140 }, ...hotCup],
  },
  {
    id: 3, categoryId: 'coffee', name: 'Cappuccino', description: 'Classic, foamy',
    price: 420, prepSeconds: 80, targetMarginBp: 7000,
    recipe: [shot, { ingredientId: 'milk', qty: 160 }, ...hotCup],
  },
  {
    id: 4, categoryId: 'coffee', name: 'Americano', description: 'Espresso and hot water',
    price: 340, prepSeconds: 50, targetMarginBp: 7000,
    recipe: [shot, ...hotCup],
  },
  {
    id: 5, categoryId: 'coffee', name: 'Mocha', description: 'Chocolate and espresso',
    price: 490, prepSeconds: 100, targetMarginBp: 7000,
    recipe: [shot, { ingredientId: 'milk', qty: 150 }, { ingredientId: 'chocolate', qty: 25 }, ...hotCup],
  },
  {
    id: 6, categoryId: 'coffee', name: 'Almond Latte', description: 'Toasted almond, light and nutty',
    price: 500, prepSeconds: 90, targetMarginBp: 7000,
    recipe: [shot, { ingredientId: 'milk', qty: 160 }, { ingredientId: 'almond', qty: 20 }, ...hotCup],
  },
  {
    id: 7, categoryId: 'coffee', name: 'Espresso', description: 'A short, strong double',
    price: 280, prepSeconds: 40, targetMarginBp: 6500,
    recipe: [shot, ...hotCup],
  },
  {
    id: 8, categoryId: 'coffee', name: 'Cortado', description: 'Equal parts espresso and milk',
    price: 390, prepSeconds: 60, targetMarginBp: 7000,
    recipe: [shot, { ingredientId: 'milk', qty: 60 }, ...hotCup],
  },
  {
    id: 9, categoryId: 'coffee', name: 'Hazelnut Latte', description: 'Roasted hazelnut, smooth',
    price: 490, prepSeconds: 90, targetMarginBp: 7000,
    recipe: [shot, { ingredientId: 'milk', qty: 160 }, { ingredientId: 'hazelnut', qty: 20 }, ...hotCup],
  },
  {
    id: 10, categoryId: 'iced', name: 'Iced Caramel Cold Brew', description: 'Slow-steeped, caramel cream',
    price: 520, prepSeconds: 70, targetMarginBp: 7000,
    recipe: [{ ingredientId: 'coldbrew', qty: 150 }, { ingredientId: 'caramel', qty: 15 }, { ingredientId: 'milk', qty: 60 }, ...icedCup],
  },
  {
    id: 11, categoryId: 'iced', name: 'Cold Brew', description: '18-hour steep, no bitterness',
    price: 450, prepSeconds: 40, targetMarginBp: 6500,
    recipe: [{ ingredientId: 'coldbrew', qty: 160 }, ...icedCup],
  },
  {
    id: 12, categoryId: 'iced', name: 'Iced Latte', description: 'Espresso over ice and milk',
    price: 460, prepSeconds: 60, targetMarginBp: 7000,
    recipe: [shot, { ingredientId: 'milk', qty: 180 }, ...icedCup],
  },
  {
    id: 13, categoryId: 'tea', name: 'Matcha Latte', description: 'Ceremonial matcha, lightly sweet',
    price: 480, prepSeconds: 80, targetMarginBp: 7000,
    recipe: [{ ingredientId: 'matcha', qty: 4 }, { ingredientId: 'milk', qty: 200 }, ...hotCup],
  },
  {
    id: 14, categoryId: 'tea', name: 'Chai Latte', description: 'Spiced black tea and milk',
    price: 440, prepSeconds: 70, targetMarginBp: 7000,
    recipe: [{ ingredientId: 'chai', qty: 120 }, { ingredientId: 'milk', qty: 120 }, ...hotCup],
  },
  {
    id: 15, categoryId: 'bakery', name: 'Pistachio Croissant', description: 'Flaky, pistachio cream',
    price: 390, prepSeconds: 20, targetMarginBp: 6000,
    recipe: [{ ingredientId: 'croissant', qty: 1 }],
  },
  {
    id: 16, categoryId: 'bakery', name: 'Banana Bread', description: 'Moist, walnut top',
    price: 320, prepSeconds: 20, targetMarginBp: 6000,
    recipe: [{ ingredientId: 'bread', qty: 1 }],
  },
];

/** Modifier groups and limits shown on Menu & prices (same as the app). */
export const modifierGroups = [
  { name: 'Size', rule: 'Pick 1', options: [['Small', -40], ['Medium', 0], ['Large', 60]] },
  { name: 'Milk', rule: 'Pick 1', options: [['Whole', 0], ['Oat', 60], ['Skim', 0]] },
  { name: 'Extras', rule: 'Up to 2', options: [['Extra shot', 80], ['Vanilla', 50], ['Caramel', 50], ['Less sweet', 0]] },
];

/** Stock per branch: on hand, par level and today's pace (uses per day). */
const stockByBranch = {
  1: {
    beans: [5200, 4000, 2600], milk: [26000, 20000, 18000], oat: [1800, 6000, 9800],
    condensed: [3200, 2000, 1500], cup: [380, 600, 260], lid: [900, 600, 260],
    caramel: [1400, 1000, 400], chocolate: [1600, 1000, 500], almond: [0, 750, 300],
    hazelnut: [1200, 750, 300], matcha: [420, 300, 120], chai: [5400, 3000, 2200],
    coldbrew: [7200, 6000, 5100], ice: [40000, 20000, 18000], croissant: [8, 12, 22], bread: [14, 10, 12],
  },
  2: {
    beans: [3100, 3000, 1900], milk: [14000, 15000, 13000], oat: [5200, 4000, 3200],
    condensed: [900, 1500, 1100], cup: [520, 450, 190], lid: [640, 450, 190],
    caramel: [800, 750, 300], chocolate: [400, 750, 300], almond: [0, 500, 200],
    hazelnut: [900, 500, 200], matcha: [300, 250, 90], chai: [2600, 2500, 1600],
    coldbrew: [3800, 4000, 3600], ice: [30000, 15000, 14000], croissant: [6, 10, 15], bread: [9, 8, 9],
  },
};

export function stockLevels(branchId) {
  const rows = stockByBranch[branchId] ?? stockByBranch[1];
  return Object.entries(rows).map(([id, [onHand, parLevel, usesPerDay]]) => ({
    ingredient: ingredients.get(id),
    onHand,
    parLevel,
    usesPerDay,
  }));
}

/** Items marked sold out at each branch (shown on the website menu). */
export const soldOutByBranch = { 1: [6], 2: [6, 5] };

/** Orders per hour today (07:00 → 20:00) and the same weekday last week. */
const ordersByHour = {
  today: [14, 38, 46, 31, 22, 19, 27, 24, 18, 21, 26, 17, 11, 6],
  lastWeek: [12, 33, 41, 30, 20, 21, 24, 22, 19, 18, 22, 15, 10, 5],
};

export function salesDay(branch) {
  const scale = branch.salesScale;
  const hours = ordersByHour.today.map((n, i) => ({
    hour: 7 + i,
    orders: Math.round(n * scale),
    lastWeek: Math.round(ordersByHour.lastWeek[i] * scale),
  }));
  return { hours, averageTicket: 612, lastWeekAverageTicket: 590, cashCounted: false };
}

/** Cups sold today by item id (scaled per branch). */
export const cupsToday = { 1: 74, 10: 41, 2: 38, 3: 33, 13: 29, 12: 27, 4: 22, 15: 19 };

export const staff = [
  { id: 1, name: 'Ali Raza', role: 'Manager', clockedIn: '6:52', status: 'in' },
  { id: 2, name: 'Hina Khan', role: 'Barista', clockedIn: '7:01', status: 'in' },
  { id: 3, name: 'Bilal Ahmed', role: 'Barista', clockedIn: null, status: 'due', due: '13:00' },
  { id: 4, name: 'Zara Siddiqui', role: 'Barista', clockedIn: null, status: 'off' },
];

export const weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/** Shift per staff per day ('' = off). Hours are used for the tip split. */
export const shifts = {
  1: ['7–15', '7–15', '7–15', '7–15', '7–15', '', ''],
  2: ['7–15', '7–15', '', '7–15', '13–21', '8–16', '8–16'],
  3: ['13–21', '13–21', '13–21', '', '13–21', '13–21', '13–21'],
  4: ['', '13–21', '13–21', '13–21', '', '16–22', '14–22'],
};

/** Forecast peak orders per hour for each weekday. */
export const forecastPeak = [42, 40, 38, 41, 52, 63, 48];

export const tipsThisWeek = 18450;

export const training = [
  { task: 'Espresso dial-in', done: [1, 2, 3] },
  { task: 'Milk texturing', done: [1, 2, 3, 4] },
  { task: 'Opening checklist', done: [1, 2] },
  { task: 'Food safety', done: [1, 2, 4] },
  { task: 'POS refunds and voids', done: [1] },
];

export const segments = [
  { id: 'regulars', name: 'Regulars', rule: '4+ visits in 30 days', count: 312, trend: '+18 this month' },
  { id: 'slipping', name: 'Slipping away', rule: 'No visit in 21+ days', count: 87, trend: '+9 this week' },
  { id: 'new', name: 'New this month', rule: 'First order this month', count: 146, trend: '+31 this week' },
  { id: 'birthdays', name: 'Birthdays', rule: 'Birthday in the next 7 days', count: 12, trend: 'Reward sent automatically' },
  { id: 'pass', name: 'Coffee Pass', rule: 'Active subscription', count: 58, trend: '3 renew this week' },
];

export const programRules = [
  '1 stamp per drink, added when the order is picked up',
  '10 stamps = 1 free drink of any size',
  'Referral: +2 stamps each after the friend’s first paid order',
  'Birthday drink: unlocked 7 days before, expires 7 days after',
];

export const campaigns = [
  { name: 'We miss you: free extra shot', segment: 'Slipping away', channel: 'WhatsApp', sent: 92, opened: 71, redeemed: 23, revenue: 13800 },
  { name: 'Iced menu is back', segment: 'Regulars', channel: 'Push', sent: 298, opened: 164, redeemed: 61, revenue: 31720 },
  { name: 'First week: 2x stamps', segment: 'New this month', channel: 'SMS', sent: 133, opened: null, redeemed: 40, revenue: 19200 },
];

/** Website beans shop. */
export const beans = [
  { id: 'house', name: 'House Blend', notes: 'Chocolate, caramel, toasted nut', weight: '250 g', price: 1800 },
  { id: 'ethiopia', name: 'Ethiopia Guji', notes: 'Peach, jasmine, black tea', weight: '250 g', price: 2400 },
  { id: 'decaf', name: 'Swiss Water Decaf', notes: 'Cocoa, brown sugar', weight: '250 g', price: 2000 },
];

export const beansSubscriptionDiscountBp = 1000;

export const coffeePass = {
  price: 3900,
  perks: ['One handcrafted drink every day', 'Skip the queue with app ordering', 'Cancel any time in the app'],
};
