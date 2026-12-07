import SwiftUI

struct RecipePhotoCredit: Identifiable {
    let assetName: String
    let photoTitle: String
    let author: String
    let licenseName: String
    let sourceURL: String
    let licenseURL: String

    var id: String { assetName }
}

/// Local food photography is keyed by the Notion page ID, which remains stable
/// when a recipe title is edited.
enum RecipePhotoCatalog {
    private static let assetsByNotionID: [String: String] = [
        "42a139d6-6571-80bf-bcea-c454528401ac": "RecipeGrilledFish",
        "42a139d6-6571-8049-9593-e9d5d1ad2d16": "RecipeStuffedEggplant",
        "42a139d6-6571-8060-aac1-f3a5e932a5be": "RecipeSoyFritters",
        "42a139d6-6571-80a9-8243-dfe053d14733": "RecipeChickenFeetStew",
        "42a139d6-6571-80cd-ac35-ccbb3c434a20": "RecipeBananaChocolateCake",
        "42a139d6-6571-809b-b1d9-db741d40ace8": "RecipeCauliflowerCasserole",
        "42a139d6-6571-800d-8aea-fde3a31696d8": "RecipeCouscousPancake",
        "42a139d6-6571-8080-984e-e17b1b6fa1e7": "RecipeQuinoaKibbeh",
        "42a139d6-6571-8014-847d-f480804b404e": "RecipeAppleOvernightOats",
        "42a139d6-6571-8086-8365-e77fb04f73f9": "RecipeCrepioca",
        "1d5139d6-6571-83c7-aa12-81cb1dfe25de": "RecipeStuffedZucchini",
        "246139d6-6571-82ac-b198-01db8de12db0": "RecipeBananaCocoaMousse",
        "6d2139d6-6571-833b-a503-0112984e715e": "RecipeBakedApple",
        "cc5139d6-6571-8218-b147-81b740236aac": "RecipeSpinachRicottaPancakes",
        "653139d6-6571-8372-a8b0-0106d4ae04cb": "RecipeYogurtFruitBowl",
        "b9b139d6-6571-8269-bfca-81e5f903dcde": "RecipeChickenWrap",
        "d15139d6-6571-8353-ae22-013e279e02ca": "RecipeRoastChicken",
        "de8139d6-6571-838f-a345-01376cc6a028": "RecipeGrilledTofu",
        "586139d6-6571-8375-b475-018ebe325d5d": "RecipeChickpeaCurry",
        "ea1139d6-6571-8298-b471-0143476f561a": "RecipeLentilSoup",
        "31c139d6-6571-82d3-87d3-81e40ad62690": "RecipeRiceBeansChicken",
        "54d139d6-6571-8266-b715-01f4db1389ff": "RecipeEggToast",
        "425139d6-6571-8022-934e-e728d073e575": "RecipeAppleCake",
        "422139d6-6571-806e-a7b3-e9ffe6a3107e": "RecipeChocolateSouffle"
    ]

    private static let creditsByAssetName: [String: RecipePhotoCredit] = [
        "RecipeGrilledFish": .init(
            assetName: "RecipeGrilledFish", photoTitle: "Grilled plated salmon fillet.jpg",
            author: "DanaTentis", licenseName: "CC0 1.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Grilled_plated_salmon_fillet.jpg",
            licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/"
        ),
        "RecipeStuffedEggplant": .init(
            assetName: "RecipeStuffedEggplant", photoTitle: "Li Wah Dim Sum — Stuffed Eggplant.jpg",
            author: "Edsel Little", licenseName: "CC BY-SA 2.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Li_Wah_Dim_Sum_-_Stuffed_Eggplant_(5339743065).jpg",
            licenseURL: "https://creativecommons.org/licenses/by-sa/2.0/"
        ),
        "RecipeSoyFritters": .init(
            assetName: "RecipeSoyFritters", photoTitle: "Twice fried tofu.jpg",
            author: "Wagaung", licenseName: "CC BY-SA 3.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Twice_fried_tofu.jpg",
            licenseURL: "https://creativecommons.org/licenses/by-sa/3.0/"
        ),
        "RecipeChickenFeetStew": .init(
            assetName: "RecipeChickenFeetStew", photoTitle: "Chicken feet 2024.jpg",
            author: "Roderick Suñaz Sumalinog", licenseName: "CC BY-SA 4.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Chicken_feet_2024.jpg",
            licenseURL: "https://creativecommons.org/licenses/by-sa/4.0/"
        ),
        "RecipeBananaChocolateCake": .init(
            assetName: "RecipeBananaChocolateCake", photoTitle: "Banana and chocolate cake.jpg",
            author: "Siobhan Leachman", licenseName: "CC0 1.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Banana_and_chocolate_cake.jpg",
            licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/"
        ),
        "RecipeCauliflowerCasserole": .init(
            assetName: "RecipeCauliflowerCasserole", photoTitle: "Creamy cauliflower casserole.jpg",
            author: "Varchar N", licenseName: "CC BY-SA 2.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Creamy_cauliflower_casserole.jpg",
            licenseURL: "https://creativecommons.org/licenses/by-sa/2.0/"
        ),
        "RecipeCouscousPancake": .init(
            assetName: "RecipeCouscousPancake", photoTitle: "Cuscuz 1.jpg",
            author: "Xandu", licenseName: "Domínio público",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Cuscuz_1.jpg",
            licenseURL: "https://commons.wikimedia.org/wiki/File:Cuscuz_1.jpg"
        ),
        "RecipeQuinoaKibbeh": .init(
            assetName: "RecipeQuinoaKibbeh", photoTitle: "Kibbe.jpg",
            author: "Miansari66", licenseName: "Domínio público",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Kibbe.jpg",
            licenseURL: "https://commons.wikimedia.org/wiki/File:Kibbe.jpg"
        ),
        "RecipeAppleOvernightOats": .init(
            assetName: "RecipeAppleOvernightOats", photoTitle: "Tropical Fruit & Nut Overnight Oats Bowl.jpg",
            author: "Sannidhishetty", licenseName: "CC BY-SA 4.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Tropical_Fruit_%26_Nut_Overnight_Oats_Bowl.jpg",
            licenseURL: "https://creativecommons.org/licenses/by-sa/4.0/"
        ),
        "RecipeCrepioca": .init(
            assetName: "RecipeCrepioca", photoTitle: "Tapioca Brasil.jpg",
            author: "Monalisa Duarte dos Reis", licenseName: "CC BY-SA 4.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Tapioca_Brasil.jpg",
            licenseURL: "https://creativecommons.org/licenses/by-sa/4.0/"
        ),
        "RecipeStuffedZucchini": .init(
            assetName: "RecipeStuffedZucchini", photoTitle: "Stuffed zucchini (12854173545).jpg",
            author: "Luca Nebuloni", licenseName: "CC BY 2.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Stuffed_zucchini_(12854173545).jpg",
            licenseURL: "https://creativecommons.org/licenses/by/2.0/"
        ),
        "RecipeBananaCocoaMousse": .init(
            assetName: "RecipeBananaCocoaMousse", photoTitle: "Chocolate banana mousse",
            author: "Marit & Toomas Hinnosaar", licenseName: "CC BY 2.0",
            sourceURL: "https://www.flickr.com/photo.gne?id=7517349302",
            licenseURL: "https://creativecommons.org/licenses/by/2.0/"
        ),
        "RecipeBakedApple": .init(
            assetName: "RecipeBakedApple", photoTitle: "Apple Goodie crisp.JPG",
            author: "JamieS93", licenseName: "CC BY-SA 3.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Apple_Goodie_crisp.JPG",
            licenseURL: "https://creativecommons.org/licenses/by-sa/3.0/"
        ),
        "RecipeSpinachRicottaPancakes": .init(
            assetName: "RecipeSpinachRicottaPancakes", photoTitle: "Spinach pancake with curd.jpg",
            author: "Herne14", licenseName: "CC BY-SA 4.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Spinach_pancake_with_curd.jpg",
            licenseURL: "https://creativecommons.org/licenses/by-sa/4.0/"
        ),
        "RecipeYogurtFruitBowl": .init(
            assetName: "RecipeYogurtFruitBowl", photoTitle: "Yogurt fruit bowl.jpg",
            author: "Jumbocombo0811", licenseName: "CC BY-SA 4.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Yogurt_fruit_bowl.jpg",
            licenseURL: "https://creativecommons.org/licenses/by-sa/4.0/"
        ),
        "RecipeChickenWrap": .init(
            assetName: "RecipeChickenWrap", photoTitle: "Lunch chicken wrap with spinach and sauce.JPG",
            author: "Tomwsulcer", licenseName: "CC0 1.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Lunch_chicken_wrap_with_spinach_and_sauce.JPG",
            licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/"
        ),
        "RecipeRoastChicken": .init(
            assetName: "RecipeRoastChicken", photoTitle: "Roasted chicken with vegetables and white rice.jpg",
            author: "HaJunkiyada", licenseName: "CC BY-SA 4.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Liat_Portal_for_Foodie_Disorder_-_Roasted_chicken_with_vegetables_and_white_rice.jpg",
            licenseURL: "https://creativecommons.org/licenses/by-sa/4.0/"
        ),
        "RecipeGrilledTofu": .init(
            assetName: "RecipeGrilledTofu", photoTitle: "Grilled tofu with vegetables",
            author: "Crystl", licenseName: "CC BY 2.0",
            sourceURL: "https://www.flickr.com/photo.gne?id=2585335734",
            licenseURL: "https://creativecommons.org/licenses/by/2.0/"
        ),
        "RecipeChickpeaCurry": .init(
            assetName: "RecipeChickpeaCurry", photoTitle: "Кари со наут и спанаќ.jpg",
            author: "Deodora333", licenseName: "CC BY-SA 4.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:%D0%9A%D0%B0%D1%80%D0%B8_%D1%81%D0%BE_%D0%BD%D0%B0%D1%83%D1%82_%D0%B8_%D1%81%D0%BF%D0%B0%D0%BD%D0%B0%D1%9C.jpg",
            licenseURL: "https://creativecommons.org/licenses/by-sa/4.0/"
        ),
        "RecipeLentilSoup": .init(
            assetName: "RecipeLentilSoup", photoTitle: "Amy's lentil vegetable soup.jpg",
            author: "Mx. Granger", licenseName: "CC0 1.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Amy%27s_lentil_vegetable_soup.jpg",
            licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/"
        ),
        "RecipeRiceBeansChicken": .init(
            assetName: "RecipeRiceBeansChicken", photoTitle: "Prato com arroz e feijão, frango grelhado.jpg",
            author: "Tet", licenseName: "CC0 1.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Prato_com_arroz_e_feij%C3%A3o%2C_frango_grelhado%2C_batata_frita%2C_salada_e_ovo_frito_como_adicionais.jpg",
            licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/"
        ),
        "RecipeEggToast": .init(
            assetName: "RecipeEggToast", photoTitle: "Scrambled eggs on toast — Floral Cafe.jpg",
            author: "Andy Li", licenseName: "CC0 1.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Scrambled_eggs_on_toast_-_Floral_Cafe_2026-02-25.jpg",
            licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/"
        ),
        "RecipeAppleCake": .init(
            assetName: "RecipeAppleCake", photoTitle: "Apple Cake.jpg",
            author: "Scarlet Skye", licenseName: "CC0 1.0",
            sourceURL: "https://commons.wikimedia.org/wiki/File:Apple_Cake.jpg",
            licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/"
        ),
        "RecipeChocolateSouffle": .init(
            assetName: "RecipeChocolateSouffle", photoTitle: "Chocolate Souffle",
            author: "Carwyn Lloyd Jones", licenseName: "CC BY 2.0",
            sourceURL: "https://www.flickr.com/photo.gne?id=7724229664",
            licenseURL: "https://creativecommons.org/licenses/by/2.0/"
        )
    ]

    static var allCredits: [RecipePhotoCredit] {
        creditsByAssetName.values.sorted { $0.photoTitle.localizedCaseInsensitiveCompare($1.photoTitle) == .orderedAscending }
    }

    static func assetName(for recipe: Recipe) -> String? {
        if let mappedName = assetsByNotionID[recipe.id] {
            return mappedName
        }
        return recipe.photoAsset
    }

    static func credit(for recipe: Recipe) -> RecipePhotoCredit? {
        guard let assetName = assetName(for: recipe) else { return nil }
        return creditsByAssetName[assetName]
    }
}

/// Displays a bundled image first, then a Notion-hosted image when available,
/// and finally a branded placeholder. All image content is cropped to its frame.
struct RecipePhoto: View {
    let recipe: Recipe

    var body: some View {
        GeometryReader { geometry in
            content
                .frame(width: geometry.size.width, height: geometry.size.height)
                .clipped()
        }
        .accessibilityLabel("Foto de \(recipe.name)")
    }

    @ViewBuilder
    private var content: some View {
        if let assetName = RecipePhotoCatalog.assetName(for: recipe) {
            Image(assetName)
                .resizable()
                .scaledToFill()
        } else if let photoURL = recipe.photoURL {
            AsyncImage(url: photoURL) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFill()
                } else {
                    placeholder
                }
            }
        } else {
            placeholder
        }
    }

    private var placeholder: some View {
        ZStack {
            LinearGradient(
                colors: [Palette.paleOrange, Palette.paper],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(.white.opacity(0.45))
                .frame(width: 96, height: 96)

            Image(systemName: recipe.icon)
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(Palette.orange)
        }
    }
}
