// The switches for this build's own changes. All are on until they are switched off, so the build
// behaves as it was made to. The page that offers them is App/VenmothSettings.m; the keys live here
// because the lyrics files, in Shared, read them.
#import <Foundation/Foundation.h>

#define SGKeyVenmothLaunchScreen @"spotifyglass.venmoth.launchScreen"
#define SGKeyVenmothCenterFooter @"spotifyglass.venmoth.centerFooter"
// Redesigned/Lyrics/SGRKaraokeView.m reads it: on, the sung words light one by one, with the words of
// a line the source timed only by its line estimated across it; off, each line lights whole as it starts.
#define SGKeyVenmothWordHighlight @"spotifyglass.venmoth.wordHighlight"
#define SGKeyVenmothWordLyrics @"spotifyglass.venmoth.wordLyrics"
// PwEevee's own sources answer Spotify's lyrics page, and EeveeSpotify's own lyrics stand down.
#define SGKeyVenmothOwnLyrics @"spotifyglass.venmoth.ownLyrics"

// Shared/Venmoth/VenmothLyrics.m, once at launch: EeveeSpotify's lyrics go off while the switch is on,
// and come back as they were when it is turned off. Takes effect at Spotify's next start.
void SGVenmothSettleLyricsSource(void);
