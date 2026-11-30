import SwiftUI

/// Offline manufacturer badge shared by collection cards and vehicle details.
struct BrandLogoView: View {
    let make: String?
    var size: CGFloat = 32

    var body: some View {
        Group {
            if let assetName = Self.assetName(for: make) {
                Image(assetName)
                    .resizable()
                    .scaledToFit()
            } else {
                Image(systemName: "car.fill")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    static func assetName(for make: String?) -> String? {
        guard let make else { return nil }
        let normalized = make
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: "-")
        let slug = aliases[normalized] ?? normalized
        return supportedBrands.contains(slug) ? "Brand-\(slug)" : nil
    }

    private static let aliases = [
        "vw": "volkswagen",
        "mercedes": "mercedes-benz",
        "mercedesbenz": "mercedes-benz",
        "mercedes-amg": "mercedes-benz",
        "mercedes-maybach": "mercedes-benz",
        "benz": "mercedes-benz",
        "chevy": "chevrolet",
        "alfa": "alfa-romeo",
        "alfaromeo": "alfa-romeo",
        "astonmartin": "aston-martin",
        "landrover": "land-rover",
        "range-rover": "land-rover",
        "rollsroyce": "rolls-royce",
        "ds-automobiles": "ds",
        "skoda-auto": "skoda",
        "ssang-yong": "ssangyong"
    ]

    private static let supportedBrands: Set<String> = [
        "abarth", "alfa-romeo", "alpine", "aston-martin", "audi", "bentley", "bmw",
        "bugatti", "buick", "byd", "cadillac", "chevrolet", "chrysler", "citroen", "cupra",
        "dacia", "daewoo", "daihatsu", "dodge", "ds", "ferrari", "fiat", "ford",
        "genesis", "gmc", "honda", "hummer", "hyundai", "infiniti", "isuzu", "jaguar",
        "jeep", "kia", "koenigsegg", "lada", "lamborghini", "lancia", "land-rover",
        "lexus", "lincoln", "lotus", "lucid", "maserati", "mazda", "mclaren",
        "mercedes-benz", "mg", "mini", "mitsubishi", "nissan", "opel", "pagani",
        "peugeot", "polestar", "pontiac", "porsche", "ram", "renault", "rivian",
        "rolls-royce", "rover", "saab", "seat", "skoda", "smart", "ssangyong",
        "subaru", "suzuki", "tata", "tesla", "toyota", "vauxhall", "volkswagen", "volvo"
    ]
}
