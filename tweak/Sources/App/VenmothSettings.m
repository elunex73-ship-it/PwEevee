// This build's own changes, in one page: the launch screen, the footer's three glyphs, and PwEevee's
// lyrics running beside EeveeSpotify's. Every switch is read when Spotify starts, so the page says so.
#import "Core/SGCore.h"
#import "Settings/SGModPage.h"
#import "Shared/Venmoth/Venmoth.h"
#import "VenmothSettings.h"

UIViewController *SGVenmothSettingsPage(void) {
    SGModRow *launch = SGSwitchRow(@"Custom loading screen",
        @"The \"Launching Spotify\" screen, with the bar that follows the app's start", SGKeyVenmothLaunchScreen);
    launch.symbol = @"sparkles.tv";
    // Off as the build ships: the screen stays Spotify green until this is turned on.
    SGModRow *miku = SGOptionRow(@"Miku style loading screen",
        @"The disc and the bar in the Miku icon's teal, without the face", SGKeyVenmothMikuSplash);
    miku.symbol = @"paintpalette";
    SGModRow *footer = SGSwitchRow(@"Centered footer buttons",
        @"Lyrics, Connect and queue spread evenly, with EeveeSpotify's wide lyrics pill put away",
        SGKeyVenmothCenterFooter);
    footer.symbol = @"rectangle.split.3x1";
    SGModRow *words = SGSwitchRow(@"Word-by-word lyrics",
        @"PwEevee's lyrics keep their lines while EeveeSpotify answers Spotify's own page",
        SGKeyVenmothWordLyrics);
    words.symbol = @"quote.bubble.fill";
    SGModRow *ownLyrics = SGSwitchRow(@"Lyrics from PwEevee's sources",
        @"EeveeSpotify's lyrics stand down, so Musixmatch and the rest answer Spotify's lyrics page too",
        SGKeyVenmothOwnLyrics);
    ownLyrics.symbol = @"music.note.list";
    ownLyrics.changed = ^(BOOL on) { SGVenmothSettleLyricsSource(); };
    return [[SGModPage alloc]
        initWithTitle:@"venmoth's tweak settings"
                intro:@"The changes in this build, on top of PwEevee and EeveeSpotify. All are on as the build ships."
             sections:@[SGNotedSection(@"This build", @[launch, miku, footer, words, ownLyrics],
                          @"The loading screen applies the next time Spotify starts. The footer and the lyrics apply after you restart Spotify.")]
               footer:nil];
}
