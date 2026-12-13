// This build's own changes, in one page: the launch screen and the footer's three glyphs. Every switch is
// read when Spotify starts, so the page says so.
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
    return [[SGModPage alloc]
        initWithTitle:@"ven's setting"
                intro:@"The changes in this build, on top of PwEevee and EeveeSpotify. All are on as the build ships."
             sections:@[SGNotedSection(@"This build", @[launch, footer],
                          @"The loading screen applies the next time Spotify starts. The footer applies after you restart Spotify.")]
               footer:nil];
}
