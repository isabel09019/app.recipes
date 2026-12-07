import SwiftUI

struct RecipePhotoCreditsView: View {
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                Text("As fotos foram redimensionadas para até 1.200 px e podem ser recortadas para caber em cada tela.")
                    .font(.system(size: 14))
                    .foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 4)

                sectionTitle("Pratos finalizados")
                ForEach(RecipePhotoCatalog.allCredits) { credit in
                    creditRow(credit)
                }

                sectionTitle("Etapas de preparo")
                    .padding(.top, 10)
                ForEach(RecipeStepPhotoCatalog.allCredits) { credit in
                    creditRow(credit)
                }
            }
            .padding(20)
        }
        .background(Palette.background)
        .navigationTitle("Créditos das fotos")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func creditRow(_ credit: RecipePhotoCredit) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(credit.assetName)
                .resizable()
                .scaledToFill()
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 5) {
                Text(credit.photoTitle)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Autoria: \(credit.author)")
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.muted)

                HStack(spacing: 12) {
                    if let sourceURL = URL(string: credit.sourceURL) {
                        Link("Origem", destination: sourceURL)
                    }
                    if let licenseURL = URL(string: credit.licenseURL) {
                        Link(credit.licenseName, destination: licenseURL)
                    }
                }
                .font(.system(size: 13, weight: .medium))
                .tint(Palette.orange)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.paper, in: RoundedRectangle(cornerRadius: 18))
    }
}
