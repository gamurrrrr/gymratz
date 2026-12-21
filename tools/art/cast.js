// Who everyone is and what they look like. Characters are drawn from this list.
// ---- The cast (one spec per character; every art direction renders from this) ----
// colour values are palette KEYS - each direction maps them to its own palette.
const CAST = {
  you:    { name: 'You', title: 'Gym Owner (player)', arche: 'Player Avatar',
            skin: 'skinM', hair: { style: 'capback', color: 'hairDark' }, cap: 'teal',
            top: { type: 'tee', color: 'yellow', logo: true }, bottom: { type: 'shorts', color: 'navy' }, shoes: 'white',
            build: { sh: 32, waist: 28, leg: 8, h: 1.0, arm: 8 }, acc: ['whistle'], expr: 'happy' },
  chad:   { name: 'Chad Pumpington', arche: 'Gym Bro',
            bio: 'Never skips chest day. Carries a 4-litre water jug called "Big Hydro". Will spot you, whether you asked or not.',
            fav: 'bench', favLabel: 'Bench Press', trait: 'Hypes up strangers',
            skin: 'skinL', hair: { style: 'flattop', color: 'blond' },
            top: { type: 'tank', color: 'red' }, bottom: { type: 'shorts', color: 'grey' }, shoes: 'white',
            build: { sh: 44, waist: 30, leg: 7, h: 1.06, arm: 12 }, acc: ['jug'], expr: 'smug' },
  jade:   { name: 'Jade Rivera', arche: 'Gym Girl',
            bio: 'Colour-coded planner, matching set, 47-step glute-day warm-up. Secretly the friendliest person in the building.',
            fav: 'squat', favLabel: 'Squat Rack', trait: 'Fixes everyone\'s form',
            skin: 'skinD', hair: { style: 'puff', color: 'hairBlack' }, scrunchie: 'pink',
            top: { type: 'sportsbra', color: 'lilac' }, bottom: { type: 'leggings', color: 'lilac' }, shoes: 'pink',
            build: { sh: 30, waist: 24, leg: 8, h: 1.0, arm: 7 }, acc: ['planner'], expr: 'focused' },
  dot:    { name: 'Nana Dot', arche: 'Gym Grandma',
            bio: '78 years young, 4\'11", deadlifts more than Chad. Brings homemade cookies. Do NOT take her spot.',
            fav: 'deadlift', favLabel: 'Deadlift Bar', trait: 'Terrifyingly strong',
            skin: 'skinP', hair: { style: 'bun', color: 'white' },
            top: { type: 'cardigan', color: 'pink' }, bottom: { type: 'trackpants', color: 'teal' }, shoes: 'white',
            build: { sh: 30, waist: 30, leg: 7, h: 0.8, arm: 8 }, acc: ['glasses', 'belt'], expr: 'fierce' },
  kai:    { name: 'Kai "Brocc" Tanaka', arche: 'Broccoli Head',
            bio: 'His favourite machine is the mirror. 3 reps, 30 selfies. Gives genuinely great compliments.',
            fav: 'mirror', favLabel: 'The Mirror', trait: 'Main-character energy',
            skin: 'skinE', hair: { style: 'broccoli', color: 'hairBrown' },
            top: { type: 'oversized', color: 'black' }, bottom: { type: 'shorts', color: 'black' }, shoes: 'white',
            build: { sh: 34, waist: 30, leg: 7, h: 1.0, arm: 8 }, acc: ['headphones', 'phone'], expr: 'cool' },
  milo:   { name: 'Milo Finch', arche: 'Newbie',
            bio: 'Day one. His gym bag weighs more than his lift. Tried to sit on the leg press. Destined to be a legend.',
            fav: 'treadmill', favLabel: 'Treadmill', trait: 'Levels up fastest',
            skin: 'skinF', hair: { style: 'messy', color: 'ginger' },
            top: { type: 'hoodie', color: 'green' }, bottom: { type: 'shorts', color: 'grey' }, shoes: 'blue',
            build: { sh: 28, waist: 26, leg: 6, h: 0.95, arm: 7 }, acc: ['bag'], expr: 'nervous' },
  bianca: { name: 'Bianca "Bandit" Cruz', arche: 'Hip-Thrust Bandit',
            bio: 'Steals the hip-thrust machine for 90 minutes and a "quick" 40-take content shoot. Always perfectly lit.',
            fav: 'hipthrust', favLabel: 'Hip Thrust', trait: 'Equipment thief',
            skin: 'skinT', hair: { style: 'long', color: 'hairBlack' }, bandana: 'purple',
            top: { type: 'crop', color: 'hotpink' }, bottom: { type: 'bikeshorts', color: 'purple' }, shoes: 'white',
            build: { sh: 30, waist: 25, leg: 8, h: 1.0, arm: 7 }, acc: ['shades', 'ringlight'], expr: 'sly' },
  tony:   { name: 'Coach Tony', arche: 'Old-School Coach', locked: true, unlock: 'Gym Lv 5',
            fav: 'bench', favLabel: 'Whistle', skin: 'skinL', hair: { style: 'capfront', color: 'grey' }, cap: 'red',
            top: { type: 'tee', color: 'navy' }, bottom: { type: 'trackpants', color: 'navy' }, shoes: 'white',
            build: { sh: 38, waist: 36, leg: 8, h: 1.02, arm: 10 }, acc: [], expr: 'smug' },
  vera:   { name: 'Zen Vera', arche: 'Yoga Wizard', locked: true, unlock: 'Buy Yoga Mat',
            fav: 'mat', favLabel: 'Yoga Mat', skin: 'skinD', hair: { style: 'bun', color: 'hairBlack' },
            top: { type: 'tee', color: 'teal' }, bottom: { type: 'leggings', color: 'teal' }, shoes: 'white',
            build: { sh: 28, waist: 24, leg: 7, h: 1.0, arm: 7 }, acc: [], expr: 'happy' },
};

// Walk-ins: the everyday members who fill the gym. Mixed looks, ages and sizes.
const guest = (skin, hair, top, bottom, shoes, build, acc = [], expr = 'happy') =>
  ({ skin, hair: { style: hair[0], color: hair[1] }, cap: hair[2], scrunchie: hair[2], bandana: hair[2],
     top: { type: top[0], color: top[1] }, bottom: { type: bottom[0], color: bottom[1] }, shoes, build, acc, expr });
const BUILD = {
  slim: { sh: 28, waist: 24, leg: 6, h: 0.98, arm: 6.5 }, average: { sh: 31, waist: 28, leg: 7, h: 1, arm: 8 },
  sturdy: { sh: 38, waist: 38, leg: 9, h: 0.98, arm: 10 }, strong: { sh: 41, waist: 30, leg: 8, h: 1.04, arm: 11 },
  plus: { sh: 36, waist: 42, leg: 10, h: 0.96, arm: 9.5 }, short: { sh: 29, waist: 28, leg: 7, h: 0.87, arm: 7.5 },
};
Object.assign(CAST, {
  // Milo grows up as you help him: first a smile, then a legend.
  milo_regular: { ...CAST.milo, acc: [], expr: 'happy' },
  milo_legend: { ...CAST.milo, top: { type: 'tank', color: 'green' }, build: { sh: 38, waist: 28, leg: 8, h: 1, arm: 11 }, acc: ['headband'], expr: 'smug' },
  guest1: guest('skinD', ['messy', 'hairBlack'], ['tee', 'sky'], ['shorts', 'navy'], 'white', BUILD.average),
  guest2: guest('skinP', ['puff', 'ginger', 'teal'], ['tee', 'teal'], ['leggings', 'navy'], 'pink', BUILD.slim, [], 'focused'),
  guest3: guest('skinE', ['capfront', 'hairBlack', 'orange'], ['tank', 'orange'], ['shorts', 'black'], 'white', BUILD.strong, [], 'focused'),
  guest4: guest('skinT', ['long', 'hairBrown', 'yellow'], ['tee', 'coral'], ['leggings', 'purple'], 'white', BUILD.plus),
  guest5: guest('skinL', ['bun', 'grey'], ['cardigan', 'sky'], ['trackpants', 'grey'], 'blue', BUILD.short, ['glasses']),
  guest6: guest('skinM', ['broccoli', 'hairDark'], ['hoodie', 'purple'], ['shorts', 'grey'], 'red', BUILD.slim, [], 'cool'),
  guest7: guest('skinD', ['bun', 'hairBlack'], ['tee', 'yellow'], ['bikeshorts', 'black'], 'orange', BUILD.sturdy),
  guest8: guest('skinF', ['flattop', 'hairBrown'], ['tee', 'lime'], ['trackpants', 'navy'], 'white', BUILD.sturdy, [], 'smug'),
  guest9: guest('skinM', ['long', 'hairBlack', 'hotpink'], ['oversized', 'mint'], ['leggings', 'black'], 'white', BUILD.average, ['headphones'], 'cool'),
  guest10: guest('skinT', ['capback', 'hairBlack', 'red'], ['tank', 'blue'], ['trackpants', 'black'], 'white', BUILD.plus, [], 'nervous'),
});

// What the player can wear. The ids match the files in game/data/looks/.
const WARDROBE = {
  skins: { porcelain: 'skinP', peach: 'skinL', honey: 'skinT', caramel: 'skinM', cocoa: 'skinD', espresso: 'skinB' },
  hairs: {
    teal_cap: ['capback', 'hairDark', 'teal'], messy: ['messy', 'hairBrown'], puff: ['puff', 'hairBlack', 'yellow'], long: ['long', 'hairDark'],
    blond_top: ['flattop', 'blond'], red_cap: ['capfront', 'hairDark', 'red'], ginger_bun: ['bun', 'ginger'], pink_long: ['long', 'hotpink'],
    mint_messy: ['messy', 'mint'], broccoli: ['broccoli', 'hairBrown'],
  },
  outfits: {
    rat_tee: { top: { type: 'tee', color: 'yellow', logo: true }, bottom: { type: 'shorts', color: 'navy' }, shoes: 'white', acc: ['whistle'] },
    blue_tee: { top: { type: 'tee', color: 'sky' }, bottom: { type: 'trackpants', color: 'black' }, shoes: 'red' },
    crop_set: { top: { type: 'crop', color: 'hotpink' }, bottom: { type: 'bikeshorts', color: 'purple' }, shoes: 'white' },
    big_black_tee: { top: { type: 'oversized', color: 'black' }, bottom: { type: 'shorts', color: 'grey' }, shoes: 'yellow' },
    red_tank: { top: { type: 'tank', color: 'red' }, bottom: { type: 'shorts', color: 'grey' }, shoes: 'white' },
    lilac_set: { top: { type: 'sportsbra', color: 'lilac' }, bottom: { type: 'leggings', color: 'lilac' }, shoes: 'pink' },
    green_hoodie: { top: { type: 'hoodie', color: 'green' }, bottom: { type: 'shorts', color: 'grey' }, shoes: 'blue' },
    nana_belt: { top: { type: 'cardigan', color: 'pink' }, bottom: { type: 'trackpants', color: 'teal' }, shoes: 'white', acc: ['belt'] },
  },
};
module.exports = { CAST, WARDROBE };
