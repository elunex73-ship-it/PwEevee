// This build's own changes, in one page: the launch screen, the footer's three glyphs, the karaoke word
// highlight and its timing slider, and PwEevee's lyrics running beside EeveeSpotify's. All but the two
// karaoke rows are read when Spotify starts, so the page says so.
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
        @"The sung words light one by one. Off, each line lights whole as it starts, as Apple Music does",
        SGKeyVenmothWordHighlight);
    highlight.symbol = @"textformat.abc";
    // The lines are drawn for the position the player reports; the sound leaves the phone a little
    // after it. A few milliseconds one way or the other is all a line needs to sit on its word.
    SGModRow *timing = SGSliderRow(@"Lyrics timing",
        @"Moves the karaoke lines against the voice: negative lights them earlier, positive later",
        -500, 500, 10,
        ^double { return SGInt(SGKeyVenmothLyricsOffset, 0); },
        ^(double value) { SGSetInt(SGKeyVenmothLyricsOffset, (NSInteger)value); },
        ^NSString *(double value) { return [NSString stringWithFormat:@"%+.0f ms", value]; });
    timing.symbol = @"timer";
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
                       SGNotedSection(@"Karaoke lyrics", @[highlight, timing],
                          @"Both apply while a song plays. Turn the highlight off to light whole lines, and move the lines with the timing slider until they land on the words you hear."),
                       SGNotedSection(@"Lyrics sources", @[words, ownLyrics],
                          @"These apply after you restart Spotify.")]
               footer:nil];
}
