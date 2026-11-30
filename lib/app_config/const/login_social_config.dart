/// IDs OAuth do Google, criados no Google Cloud Console (APIs e serviços →
/// Credenciais). Os mesmos IDs vão na variável GOOGLE_CLIENT_IDS da API.
library;

/// Cliente do tipo "iOS" (bundle `com.net.convertix.dinix`). No iOS o app
/// também precisa do "iOS URL scheme" desse cliente no Info.plist.
const String kGoogleIosClientId =
    '327149553329-v88b7eg6ndk7p07fdk6bibsof422ontq.apps.googleusercontent.com';

/// Cliente do tipo "Aplicativo da Web". No Android o token do Google é
/// emitido para ele (o cliente "Android" só identifica o app pelo SHA-1).
const String kGoogleServerClientId =
    '327149553329-sr4t408q704m41dd975okqfikpvgrs0m.apps.googleusercontent.com';

bool get googleLoginConfigurado =>
    kGoogleIosClientId.isNotEmpty || kGoogleServerClientId.isNotEmpty;
