// Prints one of the songs at the top of the playback queue as JSON, with its cover.
#import <Foundation/Foundation.h>
#import <dlfcn.h>

@interface NSObject (MRPlaybackQueueRequest)
- (instancetype)initWithRange:(NSRange)range;
- (void)setIncludeMetadata:(BOOL)include;
- (void)setArtworkWidth:(double)width;
- (void)setArtworkHeight:(double)height;
@end

typedef void (*RequestQueue)(id request, id client, id origin, dispatch_queue_t, void (^)(id queue, NSError *));

static void print(id item) {
    id metadata = [item valueForKey:@"metadata"];
    NSMutableDictionary *song = [NSMutableDictionary dictionary];
    song[@"title"] = [metadata valueForKey:@"title"];
    song[@"artist"] = [metadata valueForKey:@"trackArtistName"];
    song[@"duration"] = [metadata valueForKey:@"duration"];
    song[@"artworkData"] = [[[item valueForKey:@"artwork"] valueForKey:@"imageData"] base64EncodedStringWithOptions:0];
    if (!song[@"title"] || ![NSJSONSerialization isValidJSONObject:song]) return;
    [NSFileHandle.fileHandleWithStandardOutput writeData:[NSJSONSerialization dataWithJSONObject:song options:0 error:nil]];
}

__attribute__((visibility("default"))) void next_song(void) {
    @autoreleasepool {
        NSString *suffix = [NSString stringWithFormat:@"::%s", getenv("TOUCHTUNE_ITEM") ?: ""];
        void *mediaRemote = dlopen("/System/Library/PrivateFrameworks/MediaRemote.framework/MediaRemote", RTLD_NOW);
        RequestQueue requestQueue = mediaRemote ? dlsym(mediaRemote, "MRMediaRemoteRequestNowPlayingPlaybackQueue") : NULL;
        Class Request = NSClassFromString(@"MRPlaybackQueueRequest");
        if (!requestQueue || !Request) return;

        // The current song is 0. Two of them, in case the system moves on while we ask.
        id request = [[Request alloc] initWithRange:NSMakeRange(0, 2)];
        [request setIncludeMetadata:YES];
        [request setArtworkWidth:120];
        [request setArtworkHeight:120];

        dispatch_semaphore_t done = dispatch_semaphore_create(0);
        requestQueue(request, nil, nil, dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^(id queue, NSError *error) {
            @try {
                for (id item in [queue valueForKey:@"contentItems"])
                    if ([[item valueForKey:@"identifier"] hasSuffix:suffix]) { print(item); break; }
            } @catch (NSException *e) { fprintf(stderr, "%s\n", e.reason.UTF8String); }
            dispatch_semaphore_signal(done);
        });
        dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC));
    }
}
