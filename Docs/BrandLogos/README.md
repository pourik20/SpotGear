# Vehicle brand logos

Bundled PNG assets: `SpotGear/Assets.xcassets/BrandLogos`.

Source: [Car Logos Dataset, v2.8.0](https://github.com/filippofilip95/car-logos-dataset/tree/v2.8.0), originally collected from Carlogos.org. Each image source and download URL is recorded in `sources.json`. The thumbnails are resized to a maximum of 128 pixels for small badges and bundled for offline use.

The dataset code and metadata are MIT licensed (see `LICENSE.dataset.txt`). Brand logos remain trademarks/property of their respective owners; the dataset license does not grant trademark rights. They are used to identify vehicle manufacturers.

`BrandLogoView` normalizes case, diacritics and punctuation and maps common aliases (e.g. VW and Mercedes) to asset names. Unknown brands use a generic car icon. To add a brand, add its imageset, add its slug to `supportedBrands`, and record its source here.
