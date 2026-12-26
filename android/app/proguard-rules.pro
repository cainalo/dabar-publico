# Dabar público: sem câmera/QR. R8 desligado no build de
# release (ver build.gradle.kts); se religar, conferir com o
# log do R8 em mãos.
-keep class io.flutter.** { *; }
