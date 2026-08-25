# Project screenshots (optional)

Drop real app screenshots here and reference them from
`lib/data/portfolio_data.dart` by setting `imageAsset` on a `Project`:

```dart
Project(
  name: 'AstroOne',
  imageAsset: 'assets/images/astroone.png',
  ...
)
```

Any project without an `imageAsset` renders a generated device mockup built
from its accent colour and icon, so the grid stays visually complete until
real screenshots are added. If an image path is wrong at runtime, the card
falls back to the generated mockup rather than showing a broken image.

Recommended: portrait screenshots around 1080×2340, PNG or WebP.
