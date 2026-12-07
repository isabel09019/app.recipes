import SwiftUI

/// Preparation photos are separate from the finished-dish photos in RecipePhotoCatalog.
/// Each rule is tied to a stable Notion page ID and a zero-based step index. The text
/// signature prevents a photo from appearing if the Notion instruction at that index
/// has changed since this mapping was reviewed.
enum RecipeStepPhotoCatalog {
    private struct Rule {
        let assetName: String
        let requiredWords: [String]
    }

    private struct StepKey: Hashable {
        let recipeID: String
        let stepIndex: Int
    }

    private static let rules: [StepKey: Rule] = [
        // Filé de peixe grelhado — dourar/grelhar os filés na frigideira.
        .init(recipeID: "42a139d6-6571-80bf-bcea-c454528401ac", stepIndex: 2):
            .init(assetName: "StepFishFry", requiredWords: ["fil", "frigideira"]),

        // Berinjela recheada — cortar as berinjelas ao meio para formar as barcas.
        .init(recipeID: "42a139d6-6571-8049-9593-e9d5d1ad2d16", stepIndex: 1):
            .init(assetName: "StepEggplantCut", requiredWords: ["berinjela", "meio"]),

        // Bolinho de soja — hidratar os grãos e, em seguida, cozinhar a soja.
        .init(recipeID: "42a139d6-6571-8060-aac1-f3a5e932a5be", stepIndex: 1):
            .init(assetName: "StepSoybeansSoak", requiredWords: ["soja", "molho"]),
        .init(recipeID: "42a139d6-6571-8060-aac1-f3a5e932a5be", stepIndex: 2):
            .init(assetName: "StepSoybeansCooked", requiredWords: ["cozinhar", "pressão"]),

        // Bolo de banana — transferir a massa preparada para a forma.
        .init(recipeID: "42a139d6-6571-80cd-ac35-ccbb3c434a20", stepIndex: 4):
            .init(assetName: "StepPourBakingTray", requiredWords: ["massa", "forma"]),

        // Escondidinho de couve-flor — cozinhar os floretes até amaciarem.
        .init(recipeID: "42a139d6-6571-809b-b1d9-db741d40ace8", stepIndex: 0):
            .init(assetName: "StepCauliflowerCooked", requiredWords: ["couve-flor", "cozinhar"]),

        // Panqueca de cuscuz — espalhar a massa na frigideira.
        .init(recipeID: "42a139d6-6571-800d-8aea-fde3a31696d8", stepIndex: 3):
            .init(assetName: "StepCrepePour", requiredWords: ["frigideira", "massa"]),

        // Quibe de quinoa — quinoa cozida que será incorporada ao preparo.
        .init(recipeID: "42a139d6-6571-8080-984e-e17b1b6fa1e7", stepIndex: 1):
            .init(assetName: "StepQuinoa", requiredWords: ["quinoa", "cozinhe"]),

        // Crepioca — bater o ovo e depois levar a mistura à frigideira.
        .init(recipeID: "42a139d6-6571-8086-8365-e77fb04f73f9", stepIndex: 1):
            .init(assetName: "StepEggWhisk", requiredWords: ["ovo", "bata"]),
        .init(recipeID: "42a139d6-6571-8086-8365-e77fb04f73f9", stepIndex: 2):
            .init(assetName: "StepCrepePour", requiredWords: ["frigideira", "massinha"]),

        // Abobrinha recheada — picar o recheio e combinar a quinoa já cozida.
        .init(recipeID: "1d5139d6-6571-83c7-aa12-81cb1dfe25de", stepIndex: 1):
            .init(assetName: "StepVegetableChop", requiredWords: ["pique", "miolo"]),
        .init(recipeID: "1d5139d6-6571-83c7-aa12-81cb1dfe25de", stepIndex: 2):
            .init(assetName: "StepQuinoa", requiredWords: ["quinoa", "misture"]),

        // Maçãs assadas — preparar/cortar as maçãs antes de rechear.
        .init(recipeID: "6d2139d6-6571-833b-a503-0112984e715e", stepIndex: 1):
            .init(assetName: "StepAppleCut", requiredWords: ["maç", "corte"]),

        // Panquecas de espinafre — bater a massa e despejá-la na frigideira.
        .init(recipeID: "cc5139d6-6571-8218-b147-81b740236aac", stepIndex: 0):
            .init(assetName: "StepEggWhisk", requiredWords: ["bata", "massa"]),
        .init(recipeID: "cc5139d6-6571-8218-b147-81b740236aac", stepIndex: 2):
            .init(assetName: "StepCrepePour", requiredWords: ["frigideira", "massa"]),

        // Tofu com quinoa — cozinhar a quinoa, dourar o tofu e saltear os legumes.
        .init(recipeID: "de8139d6-6571-838f-a345-01376cc6a028", stepIndex: 0):
            .init(assetName: "StepQuinoa", requiredWords: ["quinoa", "cozinhe"]),
        .init(recipeID: "de8139d6-6571-838f-a345-01376cc6a028", stepIndex: 2):
            .init(assetName: "StepTofuFry", requiredWords: ["tofu", "frigideira"]),
        .init(recipeID: "de8139d6-6571-838f-a345-01376cc6a028", stepIndex: 3):
            .init(assetName: "StepStirFryVeg", requiredWords: ["salteie", "cenoura"]),

        // Curry de grão-de-bico e sopa de lentilha — dourar cebola antes do cozimento.
        .init(recipeID: "586139d6-6571-8375-b475-018ebe325d5d", stepIndex: 0):
            .init(assetName: "StepCookOnions", requiredWords: ["cebola", "refogue"]),
        .init(recipeID: "ea1139d6-6571-8298-b471-0143476f561a", stepIndex: 0):
            .init(assetName: "StepCookOnions", requiredWords: ["cebola", "refogue"]),
        .init(recipeID: "ea1139d6-6571-8298-b471-0143476f561a", stepIndex: 2):
            .init(assetName: "StepSoupSimmer", requiredWords: ["lentilha", "cozinhe"]),

        // Ovos na torrada — bater os ovos antes de levá-los à frigideira.
        .init(recipeID: "54d139d6-6571-8266-b715-01f4db1389ff", stepIndex: 0):
            .init(assetName: "StepEggWhisk", requiredWords: ["ovo", "bata"]),

        // Bolo de maçã — cortar a fruta e despejar a massa na forma.
        .init(recipeID: "425139d6-6571-8022-934e-e728d073e575", stepIndex: 1):
            .init(assetName: "StepAppleCut", requiredWords: ["maç", "pique"]),
        .init(recipeID: "425139d6-6571-8022-934e-e728d073e575", stepIndex: 5):
            .init(assetName: "StepPourBakingTray", requiredWords: ["forma", "transfira"]),
    ]

    private static let creditsByAssetName: [String: RecipePhotoCredit] = [
        "StepEggWhisk": .init(
            assetName: "StepEggWhisk", photoTitle: "Child whisking eggs in a glass bowl",
            author: "Tyler Golden / USDAgov", licenseName: "Domínio público (USDA)",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Kids_Cooking_(Team_Nutrition)_(20210820-FNS-UNC-0043).jpg",
            licenseURL: "https://creativecommons.org/publicdomain/mark/1.0/"
        ),
        "StepEggplantCut": .init(
            assetName: "StepEggplantCut", photoTitle: "Eggplant-sliced.jpg",
            author: "Todfox", licenseName: "Domínio público",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Eggplant-sliced.jpg",
            licenseURL: "https://creativecommons.org/publicdomain/mark/1.0/"
        ),
        "StepCauliflowerCooked": .init(
            assetName: "StepCauliflowerCooked", photoTitle: "Gekochter Blumenkohl.jpg",
            author: "A,Ocram", licenseName: "Domínio público",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Gekochter_Blumenkohl.jpg",
            licenseURL: "https://creativecommons.org/publicdomain/mark/1.0/"
        ),
        "StepFishFry": .init(
            assetName: "StepFishFry", photoTitle: "Pan fried fish, 2010 (01).jpg",
            author: "Jason Lam", licenseName: "CC BY-SA 2.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Pan_fried_fish,_2010_(01).jpg",
            licenseURL: "https://creativecommons.org/licenses/by-sa/2.0/"
        ),
        "StepCrepePour": .init(
            assetName: "StepCrepePour", photoTitle: "Pouring crêpe batter, 2013.jpg",
            author: "Didriks", licenseName: "CC BY 2.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Pouring_cr%C3%AApe_batter,_2013.jpg",
            licenseURL: "https://creativecommons.org/licenses/by/2.0/"
        ),
        "StepCookOnions": .init(
            assetName: "StepCookOnions", photoTitle: "Cooked onions in frying pan.JPG",
            author: "DocteurCosmos", licenseName: "CC BY-SA 3.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Cooked_onions_in_frying_pan.JPG",
            licenseURL: "https://creativecommons.org/licenses/by-sa/3.0/"
        ),
        "StepTofuFry": .init(
            assetName: "StepTofuFry", photoTitle: "Cooking Tofu (17073564921).jpg",
            author: "Tony Webster", licenseName: "CC BY 2.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Cooking_Tofu_(17073564921).jpg",
            licenseURL: "https://creativecommons.org/licenses/by/2.0/"
        ),
        "StepQuinoa": .init(
            assetName: "StepQuinoa", photoTitle: "Quinoa .jpg",
            author: "Mihelthod", licenseName: "CC BY-SA 3.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Quinoa_.jpg",
            licenseURL: "https://creativecommons.org/licenses/by-sa/3.0/"
        ),
        "StepVegetableChop": .init(
            assetName: "StepVegetableChop", photoTitle: "Chopping veggies.jpg",
            author: "Phil Gradwell", licenseName: "CC BY 2.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Chopping_veggies.jpg",
            licenseURL: "https://creativecommons.org/licenses/by/2.0/"
        ),
        "StepSoupSimmer": .init(
            assetName: "StepSoupSimmer", photoTitle: "Soup in a pot..JPG",
            author: "Michael W. Kolton", licenseName: "CC BY-SA 3.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Soup_in_a_pot..JPG",
            licenseURL: "https://creativecommons.org/licenses/by-sa/3.0/"
        ),
        "StepAppleCut": .init(
            assetName: "StepAppleCut", photoTitle: "Cut Apple (4604644166).jpg",
            author: "Vegan Feast Catering", licenseName: "CC BY 2.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Cut_Apple_(4604644166).jpg",
            licenseURL: "https://creativecommons.org/licenses/by/2.0/"
        ),
        "StepPourBakingTray": .init(
            assetName: "StepPourBakingTray", photoTitle: "Pouring batter into a baking tray",
            author: "Shixart1985", licenseName: "CC BY 2.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Close-up_of_a_person_pouring_ingredients_from_a_mixing_bowl_into_a_baking_tray.jpg",
            licenseURL: "https://creativecommons.org/licenses/by/2.0/"
        ),
        "StepStirFryVeg": .init(
            assetName: "StepStirFryVeg", photoTitle: "Stir Fry Vegetables in Pan.jpg",
            author: "Alabama Extension", licenseName: "CC0 1.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Stir_Fry_Vegetables_in_Pan.jpg",
            licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/"
        ),
        "StepSoybeansSoak": .init(
            assetName: "StepSoybeansSoak", photoTitle: "Soy beans in pot of water.jpg",
            author: "Dquai", licenseName: "CC BY-SA 4.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Soy_beans_in_pot_of_water.jpg",
            licenseURL: "https://creativecommons.org/licenses/by-sa/4.0/"
        ),
        "StepSoybeansCooked": .init(
            assetName: "StepSoybeansCooked", photoTitle: "Soybean cooked for cheonggukjang.jpg",
            author: "경빈마마", licenseName: "CC BY 4.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Soybean_cooked_for_cheonggukjang.jpg",
            licenseURL: "https://creativecommons.org/licenses/by/4.0/"
        )
    ]

    static var allCredits: [RecipePhotoCredit] {
        creditsByAssetName.values.sorted {
            $0.photoTitle.localizedCaseInsensitiveCompare($1.photoTitle) == .orderedAscending
        }
    }

    static func assetName(for recipe: Recipe, stepIndex: Int, stepText: String) -> String? {
        let key = StepKey(recipeID: recipe.id, stepIndex: stepIndex)
        guard let rule = rules[key],
              rule.requiredWords.allSatisfy({ stepText.localizedStandardContains($0) }) else {
            return nil
        }
        return rule.assetName
    }

    static func credit(forAssetName assetName: String) -> RecipePhotoCredit? {
        creditsByAssetName[assetName]
    }
}
