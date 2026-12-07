import SwiftUI

/// Fotos de preparo ficam separadas do catálogo de pratos prontos e são associadas
/// pelo ID estável da página do Notion e pela posição da etapa.
enum RecipeStepPhotoCatalog {
    private static let assetsByNotionID: [String: [String]] = [
        // Filé de tilápia grelhado
        "42a139d6-6571-80bf-bcea-c454528401ac": [
            "StepIngredientsPrep", "StepSeasonFish", "StepFishFry", "StepPlateServe"
        ],
        // Berinjela recheada low carb
        "42a139d6-6571-8049-9593-e9d5d1ad2d16": [
            "StepIngredientsPrep", "StepEggplantCut", "StepVegetableChop", "StepCookOnions",
            "StepMixGroundMeat", "StepLayerDish", "StepBakeOven", "StepPlateServe"
        ],
        // Bolinho de soja em grãos
        "42a139d6-6571-8060-aac1-f3a5e932a5be": [
            "StepIngredientsPrep", "StepSoybeansSoak", "StepSoybeansCooked", "StepBlenderAction",
            "StepShapeDough", "StepPlateServe"
        ],
        // Bolo de banana com aveia e chocolate
        "42a139d6-6571-80cd-ac35-ccbb3c434a20": [
            "StepIngredientsPrep", "StepBananaMash", "StepChocolateBatter", "StepChocolateAdd",
            "StepPourBakingTray", "StepBakeOven", "StepPlateServe"
        ],
        // Escondidinho de couve-flor com carne moída
        "42a139d6-6571-809b-b1d9-db741d40ace8": [
            "StepCauliflowerCooked", "StepBlenderAction", "StepMixBowl", "StepIngredientsPrep",
            "StepCookOnions", "StepLayerDish", "StepPourBakingTray", "StepBakeOven"
        ],
        // Panqueca de cuscuz
        "42a139d6-6571-800d-8aea-fde3a31696d8": [
            "StepIngredientsPrep", "StepEggWhisk", "StepMixBowl", "StepCrepePour",
            "StepPancakeCook", "StepWrapFold", "StepPlateServe"
        ],
        // Quibe assado de quinoa com creme de ricota
        "42a139d6-6571-8080-984e-e17b1b6fa1e7": [
            "StepIngredientsPrep", "StepQuinoa", "StepVegetableChop", "StepMixBowl",
            "StepMixGroundMeat", "StepLayerDish", "StepPourBakingTray", "StepLayerDish",
            "StepBakeOven", "StepPlateServe"
        ],
        // Overnight oats de maçã e canela
        "42a139d6-6571-8014-847d-f480804b404e": [
            "StepAppleOats", "StepOvernightOats"
        ],
        // Crepioca
        "42a139d6-6571-8086-8365-e77fb04f73f9": [
            "StepIngredientsPrep", "StepEggWhisk", "StepCrepePour", "StepPancakeCook", "StepWrapFold"
        ],
        // Abobrinha recheada com quinoa, queijo e tomate
        "1d5139d6-6571-83c7-aa12-81cb1dfe25de": [
            "StepVegetableChop", "StepCookOnions", "StepMixBowl", "StepWrapFold", "StepBakeOven"
        ],
        // Mousse de banana, cacau e iogurte
        "246139d6-6571-82ac-b198-01db8de12db0": [
            "StepBlenderAction", "StepMixBowl", "StepOvernightOats", "StepChocolateAdd"
        ],
        // Maçã assada com aveia, nozes e canela
        "6d2139d6-6571-833b-a503-0112984e715e": [
            "StepIngredientsPrep", "StepAppleCut", "StepMixBowl", "StepAppleOats", "StepBakeOven"
        ],
        // Panquecas integrais de ricota e espinafre
        "cc5139d6-6571-8218-b147-81b740236aac": [
            "StepEggWhisk", "StepSpinachWilt", "StepCrepePour", "StepWrapFold", "StepBakeOven"
        ],
        // Tigela de iogurte com frutas, aveia e chia
        "653139d6-6571-8372-a8b0-0106d4ae04cb": [
            "StepIngredientsPrep", "StepYogurtBerries", "StepAppleOats", "StepPlateServe"
        ],
        // Wrap integral de frango, ricota e folhas
        "b9b139d6-6571-8269-bfca-81e5f903dcde": [
            "StepMixBowl", "StepPancakeCook", "StepWrapFold", "StepPlateServe"
        ],
        // Frango assado com batata-doce e brócolis
        "d15139d6-6571-8353-ae22-013e279e02ca": [
            "StepBakeOven", "StepChickenPrep", "StepVegetableChop", "StepChickenGrill", "StepPlateServe"
        ],
        // Tofu grelhado com quinoa e legumes
        "de8139d6-6571-838f-a345-01376cc6a028": [
            "StepQuinoa", "StepTofuMarinate", "StepTofuFry", "StepStirFryVeg", "StepPlateServe"
        ],
        // Curry de grão-de-bico com espinafre
        "586139d6-6571-8375-b475-018ebe325d5d": [
            "StepCookOnions", "StepCurryStir", "StepSoupSimmer", "StepChickenCurry",
            "StepSpinachWilt", "StepPlateServe"
        ],
        // Sopa de lentilha com legumes
        "ea1139d6-6571-8298-b471-0143476f561a": [
            "StepCookOnions", "StepIngredientsPrep", "StepSoupSimmer", "StepCurryStir", "StepPlateServe"
        ],
        // Arroz, feijão, frango grelhado e salada
        "31c139d6-6571-82d3-87d3-81e40ad62690": [
            "StepRiceBeansPrep", "StepRiceCooking", "StepSoupSimmer", "StepChickenPrep",
            "StepChickenGrill", "StepVegetableChop", "StepPlateServe"
        ],
        // Pão integral com ovos mexidos e tomate
        "54d139d6-6571-8266-b715-01f4db1389ff": [
            "StepEggWhisk", "StepCookOnions", "StepEggPan", "StepPlateServe", "StepIngredientsPrep"
        ],
        // Bolo de maçã com aveia e uva-passa
        "425139d6-6571-8022-934e-e728d073e575": [
            "StepAppleOats", "StepAppleCut", "StepBlenderAction", "StepMixBowl",
            "StepChocolateBatter", "StepPourBakingTray", "StepBakeOven", "StepPlateServe"
        ],
        // Suflê de chocolate sem glúten e sem lactose
        "422139d6-6571-806e-a7b3-e9ffe6a3107e": [
            "StepIngredientsPrep", "StepEggWhisk", "StepMixBowl", "StepChocolateBatter", "StepBakeOven"
        ]
    ]

    private static let creditsByAssetName: [String: RecipePhotoCredit] = [
        "StepEggWhisk": .init(
            assetName: "StepEggWhisk", photoTitle: "Child whisking eggs in a glass bowl",
            author: "Tyler Golden / USDAgov", licenseName: "Domínio público (USDA)",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Kids_Cooking_(Team_Nutrition)_(20210820-FNS-UNC-0043).jpg",
            licenseURL: "https://creativecommons.org/publicdomain/mark/1.0/"
        ),
        "StepEggplantCut": .init(
            assetName: "StepEggplantCut", photoTitle: "Eggplant-sliced.jpg", author: "Todfox",
            licenseName: "Domínio público", sourceURL: "https://commons.wikimedia.org/wiki/File:Eggplant-sliced.jpg",
            licenseURL: "https://creativecommons.org/publicdomain/mark/1.0/"
        ),
        "StepCauliflowerCooked": .init(
            assetName: "StepCauliflowerCooked", photoTitle: "Gekochter Blumenkohl.jpg", author: "A,Ocram",
            licenseName: "Domínio público", sourceURL: "https://commons.wikimedia.org/wiki/File:Gekochter_Blumenkohl.jpg",
            licenseURL: "https://creativecommons.org/publicdomain/mark/1.0/"
        ),
        "StepFishFry": .init(
            assetName: "StepFishFry", photoTitle: "Pan fried fish, 2010 (01).jpg", author: "Jason Lam",
            licenseName: "CC BY-SA 2.0", sourceURL: "https://commons.wikimedia.org/wiki/File:Pan_fried_fish,_2010_(01).jpg",
            licenseURL: "https://creativecommons.org/licenses/by-sa/2.0/"
        ),
        "StepCrepePour": .init(
            assetName: "StepCrepePour", photoTitle: "Pouring crêpe batter, 2013.jpg", author: "Didriks",
            licenseName: "CC BY 2.0", sourceURL: "https://commons.wikimedia.org/wiki/File:Pouring_cr%C3%AApe_batter,_2013.jpg",
            licenseURL: "https://creativecommons.org/licenses/by/2.0/"
        ),
        "StepCookOnions": .init(
            assetName: "StepCookOnions", photoTitle: "Cooked onions in frying pan.JPG", author: "DocteurCosmos",
            licenseName: "CC BY-SA 3.0", sourceURL: "https://commons.wikimedia.org/wiki/File:Cooked_onions_in_frying_pan.JPG",
            licenseURL: "https://creativecommons.org/licenses/by-sa/3.0/"
        ),
        "StepTofuFry": .init(
            assetName: "StepTofuFry", photoTitle: "Cooking Tofu (17073564921).jpg", author: "Tony Webster",
            licenseName: "CC BY 2.0", sourceURL: "https://commons.wikimedia.org/wiki/File:Cooking_Tofu_(17073564921).jpg",
            licenseURL: "https://creativecommons.org/licenses/by/2.0/"
        ),
        "StepQuinoa": .init(
            assetName: "StepQuinoa", photoTitle: "Quinoa .jpg", author: "Mihelthod",
            licenseName: "CC BY-SA 3.0", sourceURL: "https://commons.wikimedia.org/wiki/File:Quinoa_.jpg",
            licenseURL: "https://creativecommons.org/licenses/by-sa/3.0/"
        ),
        "StepVegetableChop": .init(
            assetName: "StepVegetableChop", photoTitle: "Chopping veggies.jpg", author: "Phil Gradwell",
            licenseName: "CC BY 2.0", sourceURL: "https://commons.wikimedia.org/wiki/File:Chopping_veggies.jpg",
            licenseURL: "https://creativecommons.org/licenses/by/2.0/"
        ),
        "StepSoupSimmer": .init(
            assetName: "StepSoupSimmer", photoTitle: "Soup in a pot..JPG", author: "Michael W. Kolton",
            licenseName: "CC BY-SA 3.0", sourceURL: "https://commons.wikimedia.org/wiki/File:Soup_in_a_pot..JPG",
            licenseURL: "https://creativecommons.org/licenses/by-sa/3.0/"
        ),
        "StepAppleCut": .init(
            assetName: "StepAppleCut", photoTitle: "Cut Apple (4604644166).jpg", author: "Vegan Feast Catering",
            licenseName: "CC BY 2.0", sourceURL: "https://commons.wikimedia.org/wiki/File:Cut_Apple_(4604644166).jpg",
            licenseURL: "https://creativecommons.org/licenses/by/2.0/"
        ),
        "StepPourBakingTray": .init(
            assetName: "StepPourBakingTray", photoTitle: "Pouring batter into a baking tray", author: "Shixart1985",
            licenseName: "CC BY 2.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Close-up_of_a_person_pouring_ingredients_from_a_mixing_bowl_into_a_baking_tray.jpg",
            licenseURL: "https://creativecommons.org/licenses/by/2.0/"
        ),
        "StepStirFryVeg": .init(
            assetName: "StepStirFryVeg", photoTitle: "Stir Fry Vegetables in Pan.jpg", author: "Alabama Extension",
            licenseName: "CC0 1.0", sourceURL: "https://commons.wikimedia.org/wiki/File:Stir_Fry_Vegetables_in_Pan.jpg",
            licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/"
        ),
        "StepSoybeansSoak": .init(
            assetName: "StepSoybeansSoak", photoTitle: "Soy beans in pot of water.jpg", author: "Dquai",
            licenseName: "CC BY-SA 4.0", sourceURL: "https://commons.wikimedia.org/wiki/File:Soy_beans_in_pot_of_water.jpg",
            licenseURL: "https://creativecommons.org/licenses/by-sa/4.0/"
        ),
        "StepSoybeansCooked": .init(
            assetName: "StepSoybeansCooked", photoTitle: "Soybean cooked for cheonggukjang.jpg", author: "경빈마마",
            licenseName: "CC BY 4.0", sourceURL: "https://commons.wikimedia.org/wiki/File:Soybean_cooked_for_cheonggukjang.jpg",
            licenseURL: "https://creativecommons.org/licenses/by/4.0/"
        ),
        "StepIngredientsPrep": .unsplash(
            asset: "StepIngredientsPrep", title: "Fresh ingredients for cooking on a kitchen counter",
            author: "Clay Banks", page: "https://unsplash.com/photos/fresh-ingredients-for-cooking-on-a-kitchen-counter-gpcx-mOXC8Y"
        ),
        "StepRiceBeansPrep": .unsplash(
            asset: "StepRiceBeansPrep", title: "Bowls of ingredients on a kitchen counter",
            author: "Jael Rodriguez", page: "https://unsplash.com/photos/bowls-of-ingredients-on-kitchen-counter-r1VTw7WmEz8"
        ),
        "StepSpinachWilt": .unsplash(
            asset: "StepSpinachWilt", title: "Green vegetables wilting in a skillet",
            author: "Konstantinos Papadopoulos", page: "https://unsplash.com/photos/a-pan-filled-with-green-vegetables-on-top-of-a-stove-tlk31LMrEkk"
        ),
        "StepYogurtBerries": .unsplash(
            asset: "StepYogurtBerries", title: "Berries with yogurt in a glass bowl",
            author: "Dietmar Hannebohn", page: "https://unsplash.com/photos/a-glass-bowl-filled-with-berries-and-yogurt-vSBskWdd3gk"
        ),
        "StepPancakeCook": .unsplash(
            asset: "StepPancakeCook", title: "Pancake cooking in a skillet",
            author: "Gowtham AGM", page: "https://unsplash.com/photos/a-pancake-is-being-cooked-in-a-cast-iron-skillet-VnE7EOw1h1Y"
        ),
        "StepPlateServe": .unsplash(
            asset: "StepPlateServe", title: "Chef plating food for serving",
            author: "Enmanuel Abreu", page: "https://unsplash.com/photos/chef-carefully-prepares-plates-for-serving-jNH7zaOLLc8"
        ),
        "StepAppleOats": .unsplash(
            asset: "StepAppleOats", title: "Apple slices and oats arranged for breakfast",
            author: "Stephanie Sarlos", page: "https://unsplash.com/photos/a-bowl-of-oatmeal-apple-slices-and-a-spoon-on-a-cYVFvldOq5k"
        ),
        "StepChickenPrep": .unsplash(
            asset: "StepChickenPrep", title: "Raw chicken and vegetables on a board",
            author: "Satmar Meats", page: "https://unsplash.com/photos/raw-chicken-pieces-with-vegetables-on-a-wooden-board-1pj56A6OQgA"
        ),
        "StepChickenCurry": .unsplash(
            asset: "StepChickenCurry", title: "Food cooking in a skillet",
            author: "Phil Hearing", page: "https://unsplash.com/photos/a-frying-pan-filled-with-food-on-top-of-a-stove-o2R-ojoycqM"
        ),
        "StepChickenGrill": .unsplash(
            asset: "StepChickenGrill", title: "Chicken and vegetables cooking on a grill",
            author: "Kostiantyn Li", page: "https://unsplash.com/photos/a-grill-with-chicken-and-vegetables-cooking-on-it-iVP3xPuBKTM"
        ),
        "StepLayerDish": .pexels(
            asset: "StepLayerDish", title: "Preparing lasagna in a kitchen",
            author: "Mateusz Feliksik", page: "https://www.pexels.com/photo/preparing-lasagna-in-a-kitchen-13376601/"
        ),
        "StepBakeOven": .pexels(
            asset: "StepBakeOven", title: "Putting a homemade dish into the oven",
            author: "Letícia Alvares", page: "https://www.pexels.com/photo/person-baking-homemade-lasagna-in-oven-36854696/"
        ),
        "StepBananaMash": .init(
            assetName: "StepBananaMash", photoTitle: "Mashed banana in a bowl (15279725312).jpg",
            author: "Personal Creations", licenseName: "CC BY 2.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Mashed_banana_in_a_bowl_(15279725312).jpg",
            licenseURL: "https://creativecommons.org/licenses/by/2.0/"
        ),
        "StepShapeDough": .pexels(
            asset: "StepShapeDough", title: "Hands shaping dough",
            author: "Felicity Tai", page: "https://www.pexels.com/photo/dough-on-person-s-hands-7966360/"
        ),
        "StepMixBowl": .pexels(
            asset: "StepMixBowl", title: "Person stirring ingredients in a mixing bowl",
            author: "RDNE Stock project", page: "https://www.pexels.com/photo/person-stirring-on-white-mixing-bowl-8799256/"
        ),
        "StepWrapFold": .pexels(
            asset: "StepWrapFold", title: "Hands filling and folding a wrap",
            author: "Anna Stepko", page: "https://www.pexels.com/photo/hands-preparing-fresh-falafel-wrap-with-herbs-33486231/"
        ),
        "StepEggPan": .unsplash(
            asset: "StepEggPan", title: "People cooking eggs in a pan",
            author: "Dane Deaner", page: "https://unsplash.com/photos/two-woman-on-kitchen-cooking-TXHml4xX9A0"
        ),
        "StepBlenderAction": .pexels(
            asset: "StepBlenderAction", title: "Preparing a fruit smoothie in a blender",
            author: "Nicola Barts", page: "https://www.pexels.com/photo/a-person-making-smoothie-using-blender-7937006/"
        ),
        "StepOvernightOats": .pexels(
            asset: "StepOvernightOats", title: "Homemade oatmeal in a jar",
            author: "Merve", page: "https://www.pexels.com/photo/homemade-oatmeal-in-jar-18378753/"
        ),
        "StepSeasonFish": .pexels(
            asset: "StepSeasonFish", title: "Seasoning a fish fillet",
            author: "RDNE Stock project", page: "https://www.pexels.com/photo/chefs-hand-sprinkling-spices-on-fish-slice-laying-on-wrapping-paper-10432654/"
        ),
        "StepChocolateAdd": .unsplash(
            asset: "StepChocolateAdd", title: "Hands adding chocolate chunks to a bowl",
            author: "Ahmet Koç", page: "https://unsplash.com/photos/hands-adding-chocolate-chunks-to-a-glass-bowl-iVJxJmDRMQI"
        ),
        "StepChocolateBatter": .pexels(
            asset: "StepChocolateBatter", title: "Chocolate batter being mixed",
            author: "Nur Tok", page: "https://www.pexels.com/photo/rich-chocolate-cake-batter-being-mixed-31775939/"
        ),
        "StepRiceCooking": .pexels(
            asset: "StepRiceCooking", title: "Cooking and stirring a rice dish",
            author: "RDNE Stock project", page: "https://www.pexels.com/photo/a-person-cooking-a-rice-dish-4910226/"
        ),
        "StepTofuMarinate": .pexels(
            asset: "StepTofuMarinate", title: "Tofu cubes marinated with spices",
            author: "Tito Zzzz", page: "https://www.pexels.com/photo/tofu-prepared-in-a-bowl-19687407/"
        ),
        "StepCurryStir": .unsplash(
            asset: "StepCurryStir", title: "Stirring a pot of curry on the stove",
            author: "Karthick Gislen", page: "https://unsplash.com/photos/a-woman-stirring-a-pot-of-food-on-a-stove-Wj-JhBwtXVY"
        ),
        "StepMixGroundMeat": .pexels(
            asset: "StepMixGroundMeat", title: "Preparing a meat mixture in a bowl",
            author: "ShotPot", page: "https://www.pexels.com/photo/men-mixing-ground-meat-in-a-bowl-7705358/"
        )
    ]

    static var allCredits: [RecipePhotoCredit] {
        creditsByAssetName.values.sorted {
            $0.photoTitle.localizedCaseInsensitiveCompare($1.photoTitle) == .orderedAscending
        }
    }

    static func assetName(for recipe: Recipe, stepIndex: Int, stepText: String) -> String? {
        let recipeStepCount = recipe.detailedSteps.isEmpty ? recipe.steps.count : recipe.detailedSteps.count
        guard !stepText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              let assets = assetsByNotionID[recipe.id],
              assets.count == recipeStepCount,
              assets.indices.contains(stepIndex) else {
            return nil
        }
        return assets[stepIndex]
    }

    static func credit(forAssetName assetName: String) -> RecipePhotoCredit? {
        creditsByAssetName[assetName]
    }
}

private extension RecipePhotoCredit {
    static func unsplash(asset: String, title: String, author: String, page: String) -> RecipePhotoCredit {
        .init(
            assetName: asset, photoTitle: title, author: author, licenseName: "Unsplash License",
            sourceURL: page, licenseURL: "https://unsplash.com/license"
        )
    }

    static func pexels(asset: String, title: String, author: String, page: String) -> RecipePhotoCredit {
        .init(
            assetName: asset, photoTitle: title, author: author, licenseName: "Pexels License",
            sourceURL: page, licenseURL: "https://www.pexels.com/license/"
        )
    }
}
