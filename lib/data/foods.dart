import 'package:jim_bro/models/food.dart';

/// Everyday foods with their calories and protein per 100 g, from the USDA's FoodData Central (SR
/// Legacy, https://fdc.nal.usda.gov).
abstract final class Foods {
  static const oats = Food('dry oats', 379, 13.2);
  static const milk = Food('milk (2% fat)', 50, 3.3);
  static const wholeMilk = Food('whole milk', 61, 3.1);
  static const skimMilk = Food('skim milk', 34, 3.4);
  static const soyMilk = Food('soy milk', 54, 3.3);
  static const almondMilk = Food('almond milk', 15, 0.4);
  static const banana = Food('banana', 89, 1.1, piece: (one: 'banana', many: 'bananas', grams: 118));
  static const apple = Food('apple', 52, 0.3, piece: (one: 'apple', many: 'apples', grams: 182));
  static const orange = Food('orange', 47, 0.9, piece: (one: 'orange', many: 'oranges', grams: 131));
  static const pear = Food('pear', 57, 0.4, piece: (one: 'pear', many: 'pears', grams: 178));
  static const peach = Food('peach', 39, 0.9, piece: (one: 'peach', many: 'peaches', grams: 150));
  static const kiwi = Food('kiwi', 61, 1.1, piece: (one: 'kiwi', many: 'kiwis', grams: 69));
  static const grapes = Food('grapes', 69, 0.7);
  static const mango = Food('mango', 60, 0.8);
  static const pineapple = Food('pineapple', 50, 0.5);
  static const watermelon = Food('watermelon', 30, 0.6);
  static const plum = Food('plum', 46, 0.7, piece: (one: 'plum', many: 'plums', grams: 66));
  static const cherries = Food('cherries', 63, 1.1);
  static const blueberries = Food('blueberries', 57, 0.7);
  static const strawberries = Food('strawberries', 32, 0.7);
  static const raspberries = Food('raspberries', 52, 1.2);
  static const raisins = Food('raisins', 299, 3.3);
  static const dates = Food('dates', 277, 1.8, piece: (one: 'date', many: 'dates', grams: 24));
  static const egg = Food('egg', 155, 12.6, piece: (one: 'egg', many: 'eggs', grams: 50));
  static const friedEgg = Food('fried egg', 196, 13.6, piece: (one: 'fried egg', many: 'fried eggs', grams: 46));
  static const scrambledEggs = Food('scrambled eggs', 149, 10);
  static const eggWhite = Food('egg white', 52, 10.9, piece: (one: 'egg white', many: 'egg whites', grams: 33));
  static const bread = Food('whole-wheat bread', 252, 12.4,
      piece: (one: 'slice of whole-wheat bread', many: 'slices of whole-wheat bread', grams: 32));
  static const whiteBread = Food('white bread', 266, 8.8, piece: (one: 'slice of white bread', many: 'slices of white bread', grams: 29));
  static const ryeBread = Food('rye bread', 259, 8.5, piece: (one: 'slice of rye bread', many: 'slices of rye bread', grams: 32));
  static const bagel = Food('bagel', 264, 10.6, piece: (one: 'bagel', many: 'bagels', grams: 105));
  static const croissant = Food('croissant', 406, 8.2, piece: (one: 'croissant', many: 'croissants', grams: 57));
  static const tortilla = Food('flour tortilla', 297, 8, piece: (one: 'flour tortilla', many: 'flour tortillas', grams: 49));
  static const cornTortilla = Food('corn tortilla', 218, 5.7, piece: (one: 'corn tortilla', many: 'corn tortillas', grams: 24));
  static const riceCake = Food('rice cake', 387, 8.2, piece: (one: 'rice cake', many: 'rice cakes', grams: 9));
  static const cornFlakes = Food('corn flakes', 384, 5.9);
  static const granola = Food('granola', 489, 13.7);
  static const yogurt = Food('nonfat Greek yogurt', 59, 10.2);
  static const wholeMilkGreekYogurt = Food('whole milk Greek yogurt', 97, 9);
  static const plainYogurt = Food('plain yogurt', 61, 3.5);
  static const cottageCheese = Food('cottage cheese (2% fat)', 81, 10.4);
  static const creamCheese = Food('cream cheese', 350, 6.2);
  static const mozzarella = Food('mozzarella', 254, 24.3);
  static const feta = Food('feta', 265, 14.2);
  static const cheddar = Food('cheddar', 410, 24.2);
  static const gouda = Food('gouda', 356, 24.9);
  static const parmesan = Food('parmesan', 420, 28.4);
  static const ricotta = Food('ricotta', 138, 11.4);
  static const butter = Food('butter', 717, 0.8);
  static const cream = Food('cream (heavy)', 340, 2.8);
  static const sourCream = Food('sour cream', 198, 2.4);
  static const almonds = Food('almonds', 579, 21.1);
  static const walnuts = Food('walnuts', 654, 15.2);
  static const cashews = Food('cashews', 553, 18.2);
  static const hazelnuts = Food('hazelnuts', 628, 14.9);
  static const pistachios = Food('pistachios', 560, 20.2);
  static const peanuts = Food('peanuts', 587, 24.4);
  static const peanutButter = Food('peanut butter', 598, 22.2);
  static const almondButter = Food('almond butter', 614, 21);
  static const sunflowerSeeds = Food('sunflower seeds', 584, 20.8);
  static const pumpkinSeeds = Food('pumpkin seeds', 559, 30.2);
  static const chiaSeeds = Food('chia seeds', 486, 16.5);
  static const flaxseed = Food('flaxseed', 534, 18.3);
  static const honey = Food('honey', 304, 0.3);
  static const jam = Food('jam', 278, 0.4);
  static const sugar = Food('sugar', 387, 0);
  static const mapleSyrup = Food('maple syrup', 260, 0);
  static const oliveOil = Food('olive oil', 884, 0);
  static const sunflowerOil = Food('sunflower oil', 884, 0);
  static const mayonnaise = Food('mayonnaise', 680, 1);
  static const ketchup = Food('ketchup', 101, 1);
  static const darkChocolate = Food('dark chocolate', 598, 7.8);
  static const milkChocolate = Food('milk chocolate', 535, 7.7);
  static const iceCream = Food('ice cream', 207, 3.5);
  static const potatoChips = Food('potato chips', 532, 6.4);
  static const popcorn = Food('air-popped popcorn', 387, 12.9);
  static const pretzels = Food('pretzels', 384, 10);
  static const cookies = Food('cookies', 492, 5.1, piece: (one: 'cookie', many: 'cookies', grams: 12.2));
  static const hummus = Food('hummus', 237, 7.8);
  static const avocado = Food('avocado', 160, 2);
  static const tomatoes = Food('tomatoes', 18, 0.9);
  static const cucumber = Food('cucumber', 15, 0.7);
  static const bellPepper = Food('bell pepper', 26, 1);
  static const carrots = Food('carrots', 41, 0.9);
  static const lettuce = Food('lettuce', 15, 1.4);
  static const onions = Food('onions', 40, 1.1);
  static const mushrooms = Food('mushrooms', 22, 3.1);
  static const zucchini = Food('zucchini', 17, 1.2);
  static const spinach = Food('spinach', 23, 2.9);
  static const cabbage = Food('cabbage', 25, 1.3);
  static const olives = Food('olives', 116, 0.8);
  static const corn = Food('corn', 96, 3.4);
  static const peas = Food('peas', 84, 5.4);
  static const cookedBroccoli = Food('cooked broccoli', 35, 2.4);
  static const cookedCauliflower = Food('cooked cauliflower', 23, 1.8);
  static const cookedGreenBeans = Food('cooked green beans', 35, 1.9);
  static const cookedAsparagus = Food('cooked asparagus', 22, 2.4);
  static const cookedRice = Food('cooked rice', 130, 2.7);
  static const cookedBrownRice = Food('cooked brown rice', 123, 2.7);
  static const cookedPasta = Food('cooked pasta', 158, 5.8);
  static const cookedWholeWheatPasta = Food('cooked whole-wheat pasta', 149, 6);
  static const cookedQuinoa = Food('cooked quinoa', 120, 4.4);
  static const cookedCouscous = Food('cooked couscous', 112, 3.8);
  static const cookedBulgur = Food('cooked bulgur', 83, 3.1);
  static const cookedBuckwheat = Food('cooked buckwheat', 92, 3.4);
  static const bakedPotatoes = Food('baked potatoes', 93, 2.5);
  static const boiledPotatoes = Food('boiled potatoes', 87, 1.9);
  static const mashedPotatoes = Food('mashed potatoes', 113, 1.9);
  static const frenchFries = Food('french fries', 312, 3.4);
  static const bakedSweetPotatoes = Food('baked sweet potatoes', 90, 2);
  static const cookedLentils = Food('cooked lentils', 116, 9);
  static const cannedChickpeas = Food('canned chickpeas, drained', 139, 7);
  static const cookedBlackBeans = Food('cooked black beans', 132, 8.9);
  static const cookedKidneyBeans = Food('cooked kidney beans', 127, 8.7);
  static const bakedBeans = Food('baked beans', 94, 4.8);
  static const edamame = Food('edamame', 121, 11.9);
  static const firmTofu = Food('firm tofu', 144, 17.3);
  static const tempeh = Food('tempeh', 192, 20.3);
  static const tomatoSauce = Food('tomato sauce', 50, 1.4);
  static const cookedChickenBreast = Food('cooked chicken breast', 165, 31);
  static const cookedChickenThigh = Food('cooked chicken thigh', 179, 24.8);
  static const chickenNuggets = Food('chicken nuggets', 268, 12);
  static const cookedTurkeyBreast = Food('cooked turkey breast', 127, 27);
  static const turkeyBreastSlices = Food('turkey breast slices', 106, 14.8);
  static const cookedLeanGroundBeef = Food('cooked lean ground beef', 230, 28.4);
  static const beefSteak = Food('beef steak', 170, 29.3);
  static const cookedPorkChop = Food('cooked pork chop', 180, 26.8);
  static const ham = Food('ham', 164, 16.6);
  static const bacon = Food('bacon', 468, 33.9);
  static const sausage = Food('sausage', 325, 18.5);
  static const salami = Food('salami', 336, 21.9);
  static const cookedSalmon = Food('cooked salmon', 206, 22.1);
  static const smokedSalmon = Food('smoked salmon', 117, 18.3);
  static const cookedCod = Food('cooked cod', 105, 22.8);
  static const cookedShrimp = Food('cooked shrimp', 99, 24);
  static const cannedTuna = Food('canned tuna in water, drained', 116, 25.5);
  static const cannedSardines = Food('canned sardines', 208, 24.6);
  static const fishSticks = Food('fish sticks', 277, 11, piece: (one: 'fish stick', many: 'fish sticks', grams: 28));
  static const wheyProteinPowder = Food('whey protein powder', 352, 78.1);
  static const soyProteinPowder = Food('soy protein powder', 335, 88.3);
  static const pizza = Food('pizza', 268, 10.4);
  static const cheeseburger = Food('cheeseburger', 308, 16.5, piece: (one: 'cheeseburger', many: 'cheeseburgers', grams: 91));
  static const hamburger = Food('hamburger', 297, 16.5, piece: (one: 'hamburger', many: 'hamburgers', grams: 78));
  static const orangeJuice = Food('orange juice', 45, 0.7);
  static const appleJuice = Food('apple juice', 46, 0.1);
  static const cola = Food('cola', 37, 0.1);
  static const beer = Food('beer', 43, 0.5);
  static const redWine = Food('red wine', 85, 0.1);
  static const coffee = Food('coffee', 1, 0.1);
  static const pancakes = Food('pancakes', 227, 6.4, piece: (one: 'pancake', many: 'pancakes', grams: 38));
  static const chickenNoodleSoup = Food('chicken noodle soup', 24, 1.2);

  static const all = [
    oats,
    milk,
    wholeMilk,
    skimMilk,
    soyMilk,
    almondMilk,
    banana,
    apple,
    orange,
    pear,
    peach,
    kiwi,
    grapes,
    mango,
    pineapple,
    watermelon,
    plum,
    cherries,
    blueberries,
    strawberries,
    raspberries,
    raisins,
    dates,
    egg,
    friedEgg,
    scrambledEggs,
    eggWhite,
    bread,
    whiteBread,
    ryeBread,
    bagel,
    croissant,
    tortilla,
    cornTortilla,
    riceCake,
    cornFlakes,
    granola,
    yogurt,
    wholeMilkGreekYogurt,
    plainYogurt,
    cottageCheese,
    creamCheese,
    mozzarella,
    feta,
    cheddar,
    gouda,
    parmesan,
    ricotta,
    butter,
    cream,
    sourCream,
    almonds,
    walnuts,
    cashews,
    hazelnuts,
    pistachios,
    peanuts,
    peanutButter,
    almondButter,
    sunflowerSeeds,
    pumpkinSeeds,
    chiaSeeds,
    flaxseed,
    honey,
    jam,
    sugar,
    mapleSyrup,
    oliveOil,
    sunflowerOil,
    mayonnaise,
    ketchup,
    darkChocolate,
    milkChocolate,
    iceCream,
    potatoChips,
    popcorn,
    pretzels,
    cookies,
    hummus,
    avocado,
    tomatoes,
    cucumber,
    bellPepper,
    carrots,
    lettuce,
    onions,
    mushrooms,
    zucchini,
    spinach,
    cabbage,
    olives,
    corn,
    peas,
    cookedBroccoli,
    cookedCauliflower,
    cookedGreenBeans,
    cookedAsparagus,
    cookedRice,
    cookedBrownRice,
    cookedPasta,
    cookedWholeWheatPasta,
    cookedQuinoa,
    cookedCouscous,
    cookedBulgur,
    cookedBuckwheat,
    bakedPotatoes,
    boiledPotatoes,
    mashedPotatoes,
    frenchFries,
    bakedSweetPotatoes,
    cookedLentils,
    cannedChickpeas,
    cookedBlackBeans,
    cookedKidneyBeans,
    bakedBeans,
    edamame,
    firmTofu,
    tempeh,
    tomatoSauce,
    cookedChickenBreast,
    cookedChickenThigh,
    chickenNuggets,
    cookedTurkeyBreast,
    turkeyBreastSlices,
    cookedLeanGroundBeef,
    beefSteak,
    cookedPorkChop,
    ham,
    bacon,
    sausage,
    salami,
    cookedSalmon,
    smokedSalmon,
    cookedCod,
    cookedShrimp,
    cannedTuna,
    cannedSardines,
    fishSticks,
    wheyProteinPowder,
    soyProteinPowder,
    pizza,
    cheeseburger,
    hamburger,
    orangeJuice,
    appleJuice,
    cola,
    beer,
    redWine,
    coffee,
    pancakes,
    chickenNoodleSoup,
  ];

  static final _byName = {for (final food in all) food.name.toLowerCase(): food};

  static Food? find(String? name) => _byName[name?.trim().toLowerCase()];
}
