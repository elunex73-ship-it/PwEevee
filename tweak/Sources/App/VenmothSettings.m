// This build's own changes, in one page: the redesign look, the launch screen, the footer's three glyphs,
// the karaoke word highlight, and PwEevee's lyrics running beside EeveeSpotify's. All but the highlight are
// read when Spotify starts, so the page says so.
#import "Core/SGCore.h"
#import "Settings/SGModPage.h"
#import "Shared/Venmoth/Venmoth.h"
#import "Pages.h"
#import "Settings/SGPageStyle.h"
#import "VenmothSettings.h"

#define SGKeyVenmothRedesignUI SGKeyRedesign

static SGModRow *redesignRow(void) {
    if (!SGRedesignAvailable()) {
        SGModRow *row = SGStatActionRow(@"Redesign UI", @"Smooth liquid glass look",
            ^NSString *{ return @"Needs iOS 26"; }, ^{
                UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Redesign UI"
                    message:[NSString stringWithFormat:@"The redesign is built on Liquid Glass, which iOS 26 draws and no earlier version can. This phone runs iOS %@, so the tweak keeps Spotify's own look.", UIDevice.currentDevice.systemVersion]
                    preferredStyle:UIAlertControllerStyleAlert];
                [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:nil]];
                [SGTopController() presentViewController:alert animated:YES completion:nil];
            });
        return SGWithSymbol(row, @"sparkles");
    }
    SGModRow *row = SGSwitchRow(@"Redesign UI",
        @"Smooth liquid glass buttons, bars and cards, with warm highlights and soft motion. Off, Spotify keeps its own look",
        SGKeyVenmothRedesignUI);
    row.symbol = @"sparkles";
    row.info = SGRedesignedUIInfo;
    row.changed = ^(BOOL on) {
        SGSetRedesignedUI(on);
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Restart Spotify"
            message:on ? @"The liquid glass look takes over when Spotify starts again. Spotify closes now; open it again to see it."
                       : @"Spotify's own look comes back when Spotify starts again. Spotify closes now; open it again to see it."
            preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"Later" style:UIAlertActionStyleCancel handler:nil]];
        [alert addAction:[UIAlertAction actionWithTitle:@"Restart now" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) { SGRestartSpotify(); }]];
        [SGTopController() presentViewController:alert animated:YES completion:nil];
    };
    return row;
}

UIViewController *SGVenmothSettingsPage(void) {
    SGModRow *redesign = redesignRow();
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
    NSString *lookNote = SGRedesignAvailable()
        ? @"The redesign takes over the next time Spotify starts. Off, Spotify's own look returns after a restart."
        : @"The redesign needs iOS 26; this phone keeps Spotify's own look.";
    return [[SGModPage alloc]
        initWithTitle:@"ven's setting"
                intro:@"The changes in this build, on top of PwEevee and EeveeSpotify. All are on as the build ships."
             sections:@[SGNotedSection(@"Look", @[redesign], lookNote),
                       SGNotedSection(@"This build", @[launch, footer],
                          @"The loading screen applies the next time Spotify starts. The footer applies after you restart Spotify."),
                       SGNotedSection(@"Karaoke lyrics", @[highlight],
                          @"Applies while a song plays. Off, the lines light whole as each one starts, the way Apple Music lights a line it has no word times for."),
                       SGNotedSection(@"Lyrics sources", @[words, ownLyrics],
                          @"These apply after you restart Spotify.")]
               footer:nil];
}
