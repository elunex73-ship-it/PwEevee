// The switches for this build's own changes. All three are on until they are switched off, so the
// build behaves as it was made to. The page that offers them is App/VenmothSettings.m; the keys live
// here because the lyrics files, in Shared, read them.
#import <Foundation/Foundation.h>

#define SGKeyVenmothLaunchScreen @"spotifyglass.venmoth.launchScreen"
#define SGKeyVenmothCenterFooter @"spotifyglass.venmoth.centerFooter"
#define SGKeyVenmothWordLyrics @"spotifyglass.venmoth.wordLyrics"
// PwEevee's own sources answer Spotify's lyrics page, and EeveeSpotify's own lyrics stand down.
#define SGKeyVenmothOwnLyrics @"spotifyglass.venmoth.ownLyrics"
// The launch screen's disc and bar in the Miku icon's teal. Off as the build ships.
#define SGKeyVenmothMikuSplash @"spotifyglass.venmoth.mikuSplash"

// Shared/Venmoth/VenmothLyrics.m, once at launch: EeveeSpotify's lyrics go off while the switch is on,
// and come back as they were when it is turned off. Takes effect at Spotify's next start.
void SGVenmothSettleLyricsSource(void);
