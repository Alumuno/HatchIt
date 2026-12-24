# Watermarking Standard
1. Visible: copyright header in every source file + LICENSE/NOTICE at root.
2. Invisible canary: unique per-recipient identifier embedded in comments,
   variable naming order, and asset metadata. Each copy handed out gets its
   own canary ID, logged with recipient + date. A leak names its source.
3. Asset fingerprint: SHA-256 manifest of every file, signed and dated.
   Any redistributed file can be matched to its origin copy.
4. Image steganography: imperceptible LSB watermark in key art exports,
   plus EXIF copyright + creator fields.
5. Build watermark: version string + build ID embedded in exported apps,
   tied to buyer email hash (never the raw email).
6. Honeypot files: uniquely named decoy modules per copy; if one surfaces
   publicly, the source copy is identified.
