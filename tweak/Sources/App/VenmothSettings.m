// This build's own changes, in one page: the launch screen, the footer's three glyphs, the karaoke word
// highlight, and PwEevee's lyrics running beside EeveeSpotify's. All but the highlight are read when
// Spotify starts, so the page says so.
#import "Core/SGCore.h"
#import "Settings/SGModPage.h"
#import "Shared/Venmoth/Venmoth.h"
#import "VenmothSettings.h"

UIViewController *SGVenmothSettingsPage(void) {
    SGModRow *launch = SGSwitchRow(@"Custom loading screen",
        @"The \"Launching Spotify\" screen, with the bar that follows the app's start", SGKeyVenmothLaunchScreen);
    launch.symbol = @"sparkles.tv";
    SGModRow *footer = SGSwitchRow(@"Centered footer buttons",
        @"Lyrics, Connect and queue spread evenly, with EeveeSpotify's wide lyrics pill put away",
        SGKeyVenmothCenterFooter);
    footer.symbol = @"rectangle.split.3x1";
    SGModRow *highlight = SGSwitchRow(@"Karaoke word highlight",
        @"The sung words light one by one, and words a source timed only by the line are estimated across it. Off, each line lights whole as it starts",
        SGKeyVenmothWordHighlight);
    highlight.symbol = @"textformat.abc";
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
        initWithTitle:@"ven's setting"
                intro:@"The changes in this build, on top of PwEevee and EeveeSpotify. All are on as the build ships."
             sections:@[SGNotedSection(@"This build", @[launch, footer],
                          @"The loading screen applies the next time Spotify starts. The footer applies after you restart Spotify."),
                       SGNotedSection(@"Karaoke lyrics", @[highlight],
                          @"Applies while a song plays. Off, the lines light whole as each one starts, the way Apple Music lights a line it has no word times for."),
                       SGNotedSection(@"Lyrics sources", @[words, ownLyrics],
                          @"These apply after you restart Spotify.")]
               footer:nil];
}
