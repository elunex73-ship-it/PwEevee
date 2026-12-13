// EeveeSpotify's lyrics answer Spotify's own lyrics page by replacing it, and its test server has been
// answering most tracks with nothing, which leaves the page empty. With "Lyrics from PwEevee's sources"
// on, EeveeSpotify is told not to replace the lyrics (its setting 4), so Spotify's page is PwEevee's
// sources' to answer, the same sources the karaoke view already shows. The value it had is kept, and
// put back the moment the switch is turned off. EeveeSpotify reads its setting at launch, so a change
// here shows at the next start.
#import "Core/SGCore.h"
#import "Shared/Venmoth/Venmoth.h"
#import "Shared/LyricsSources/LyricsSources.h"

// EeveeSpotify's key, in the standard defaults; 4 is "Do not replace lyrics".
static NSString *const kEeveeLyricsSource = @"lyricsSource";
// What it was before this build took it away, so turning the switch off gives it back.
static NSString *const kEeveeSourceSaved = @"spotifyglass.venmoth.eeveeLyricsSource";

void SGVenmothSettleLyricsSource(void) {
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    if (SGEnabled(SGKeyVenmothOwnLyrics)) {
        id current = [defaults objectForKey:kEeveeLyricsSource];
        if ([current respondsToSelector:@selector(integerValue)] && [current integerValue] == 4) return;
        BOOL takingOver = [defaults objectForKey:kEeveeSourceSaved] == nil;
        if (current) [defaults setObject:current forKey:kEeveeSourceSaved];
        [defaults setInteger:4 forKey:kEeveeLyricsSource];
        // Spotify offers its lyrics card only on tracks its own metadata says have lyrics; the mod
        // offers it on every track while this is on, which is the whole point of taking the page over.
        if (takingOver) SGSetEnabled(SGKeyLyricsAllTracks, YES);
        SGLog(@"lyrics: EeveeSpotify's own lyrics are off (were %@), PwEevee's sources answer its page", current ?: @"unset");
        return;
    }
    id saved = [defaults objectForKey:kEeveeSourceSaved];
    if (!saved) return;
    [defaults setObject:saved forKey:kEeveeLyricsSource];
    [defaults removeObjectForKey:kEeveeSourceSaved];
    SGLog(@"lyrics: EeveeSpotify's own lyrics are back (%@)", saved);
}

// Early enough that EeveeSpotify's first read of the setting finds it already written.
__attribute__((constructor)) static void sg_venmothLyricsEntry(void) {
    SGVenmothSettleLyricsSource();
}
