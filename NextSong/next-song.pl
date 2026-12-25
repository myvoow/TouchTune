#!/usr/bin/perl
# macOS lets perl read the playback queue, but not TouchTune: perl loads the library that does it.
# Usage: next-song.pl NextSong.dylib ITEM_NUMBER
use strict;
use warnings;
use DynaLoader;

my ($path, $number) = @ARGV;
$ENV{TOUCHTUNE_ITEM} = $number;
my $library = DynaLoader::dl_load_file($path, 0) or die DynaLoader::dl_error();
my $symbol = DynaLoader::dl_find_symbol($library, "next_song") or die DynaLoader::dl_error();
DynaLoader::dl_install_xsub("main::next_song", $symbol);
main::next_song();
