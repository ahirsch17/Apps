# Grade

Color grading for photos and videos you're about to post. Pick a look (each one is a 3D LUT), fix the light, then change individual colors in the photo: whiter teeth, bluer water, greener grass. It keeps the shading, so it doesn't look like a filter. Edit one shot from a trip or a couple shoot and paste the edit onto the rest.

Ready for the App Store.

## How it works

| Piece | Behavior |
|-------|----------|
| Auto | Opens for every new photo and edits it part by part. On-device models read depth (Depth Anything V2) and what's in the frame (DETR), alongside Vision's subject cut-outs, faces and attention. Grade guesses whether it's a person, an animal or thing, or scenery, and where the light comes from, then edits subject, background, sky, water, greenery, path and foreground separately. A sunset sky is split so the top goes deeper and the horizon stays warm, flowers in shade are lifted, and a dark foreground is opened up when it holds the subject. A dark animal is lifted and warmed, frost stays bright and cool, a hazy rock pile is cleared, and a dark desert under a sunset is opened up while the butte stays dark. A small person on a forest trail is still the subject: the canopy falls back, the path stays readable, and the light comes from the brighter side of the trees. A flat gray mountain gains contrast and cloud shape; the sky is not washed brighter. A gray overcast sky keeps its cloud shape instead of turning cyan. A pastel sunset keeps the church and the trees readable. A dark animal in a bright field stays readable and warm. A blue-hour monument is opened up while the sky stays deep. A dusk ridge stays a dark silhouette under the sky, and the headlights stay the light on the road. An indoor pair keeps both people, the floor stays dark, and the wall steps back. A face that is already lit stays close to the photo; a dark face is opened up. A sunny square with a clear blue sky stays close to the photo too: the stone keeps its color, and a person in that light is not warmed like a dark rider. The subject edit stays on the main person, so other people in the frame and the space around the subject are not lifted with them. A dark gym keeps its dark floor, and skin that is already readable keeps its color. A crushed rider in a dark garage is opened up with the bike, the floor steps down, the ceiling keeps its shape, and the overhead lamp gets a pool of light. A clipped white sky is brought down from white; clouds that are no longer in the photo are not invented. If the sky or subject is hard to read, Auto says so and you can tap the subject, drag the light, or paint what to bring out. Side light is strengthened: the lit side of the subject is warmed and given more detail, the shadow side and the far side of the frame go darker, competing brights come down, and the edges fall off. Tap or circle the subject, paint to add or remove, drag the light, and paint what to bring out or tone down. Natural, Golden, Moody and Cinema moods, an overall strength, and per-part strength under Adjust. |
| Looks | 19 built-in looks in Portrait (Bright & Airy, Portra, Golden Hour, Peach), Travel (Vivid, Azure, Tropical, Teal & Orange, Sunset Pop, Desert), Film (Cinema, Green Film, Vintage, Matte, Pastel), Moody (Moody, Nordic) and B&W (Noir, Soft B&W). Cinema is the soft film grade: teal shadows and water, creamy highlights, olive greens, lifted blacks, previewed on your own photo. Each one is a recipe (white balance, curve, fade, split tone, per-hue shifts) baked into a 33×33×33 LUT and applied with Core Image. Vibrance and per-hue shifts leave near-whites and skin alone, so white dresses and clouds don't pick up a tint. Strength slider. |
| Protect skin | On by default. Pulls skin tones back toward the original so faces don't go orange or green under strong looks. |
| Cinematic | One tap grades the photo from its own histogram: light, white balance, teal shadows and warm highlights, softer on portraits and darker at night. On top of a look it only sets the light. Tap again to undo. |
| Tune | Light: brightness, contrast, blacks, recover highlights, lift shadows. Color: warmth, tint, saturation, vibrance. Finish: clarity, fade, soften highlights, glow, vignette, grain. Split toning, black & white. |
| Color | Grade lists what it found in the photo (Skin, Sky, Water, Greenery, Golden light, Whites); tap one, or tap any color yourself. Similar colors are found by distance in LCh (lightness counts least, so shadowed and lit parts of the same thing match), and the change is relative, not a fill. Grass keeps its texture, teeth keep their shading. Suggestions depend on what you picked (off-white: Clean white; greens: Lush, Teal, Golden; skin: Glow, Less red…), or pick an exact color. Range slider, "show selection" view. |
| Area | Optional mask per color change: brush, lasso, erase, adjustable edge softness. Example: tap a tooth, choose Clean white, lasso the face. Teeth and eye whites go white; skin, lips and the white shirt below don't change. |
| Crop | 4:5 (feed), 1:1, 9:16 (Stories / Reels / TikTok), 16:9, 3:2. Drag to reposition, zoom slider. Applied on export for photos and videos. |
| Match | Copy the colors of a reference photo (Lab mean/std transfer, partly on lightness so faces don't blow out). Or match one of your other shots so a set looks consistent. Saved matches adapt to each photo. |
| Sets | Added photos are graded automatically. Open only the ones that need a fix. Grade all does the same for any photo still ungraded. Copy an edit and paste it onto one photo or all of them. Color changes carry over by color, not position; drawn areas and the Auto edit stay with their photo. Save all exports everything edited. |
| Undo | Undo / redo for every change. Slider drags count as one step. |
| Share | Renders at full quality and opens the share sheet (Instagram, Messages, AirDrop), or saves to Photos. |
| Your looks | Save the current look + Tune as a LUT, import `.cube` files, export `.cube` for Lightroom / CapCut / Premiere / Resolve. |
| Video | Same edit applied per frame (`AVVideoComposition` + Core Image), including crop and moving grain. Live preview player, export to Photos. Masks are fixed to the frame (no tracking). Auto is for photos only. |

Render order, same for preview and export: Auto → highlights/shadows → look → Tune → color changes inside their areas → glow / vignette / grain → crop. Photos export at full resolution as JPEG with original metadata, in the original's color space (Display P3 for iPhone photos). Previews run on a 1600 px copy.

## Install

Requires iOS 17+.

```bash
cd Grade && xcodegen generate   # optional, the .xcodeproj is checked in
```

Open `Grade.xcodeproj`, set your signing team, run. Grade only asks for "add to Photos" access; the photo picker doesn't need library permission.

Run the tests with `xcodebuild -project Grade.xcodeproj -scheme Grade -destination "platform=iOS Simulator,name=iPhone 16" test`.

The Auto models are Apache 2.0 licensed; see `Grade/ML/ModelLicenses.txt`.

CI builds the app for the simulator on every change to `Grade/` (`.github/workflows/grade.yml`).

## Layout

```
Grade/
  Engine/   LUT math, looks, effects, crop, auto fix, scene reading and editing, color finder, color shifts, masks, render pipeline, export, .cube files
  ML/       Depth and scene models used by Auto
  Models/   Media items, edit state, copy/paste, importing
  Store/    Look library (saved looks on disk), editor session (undo, preview, Auto, color picks)
  Views/    Library grid, editor, Auto / Looks / Tune / Color / Match / Crop panels
```
