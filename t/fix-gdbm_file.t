use strict;
use warnings;
use Cwd 'abs_path';
use File::Temp 'tempdir';
use File::Path 'make_path';
use Test::More;

my $cwd = abs_path('.');
my $script = abs_path('fix-gdbm_file.pl');
open my $in, '<', $script or die $!;
my $data = do { local $/; <$in> };
$data =~ s/.*^__DATA__\n//ms or die 'missing test data';

my $dir = tempdir(CLEANUP => 1);
local $ENV{TMPDIR} = $dir;
chdir $dir or die $!;
for my $version (qw(perl-5.28.3 perl-5.28.4)) {
    make_path("$version/ext/GDBM_File/t");
    system('tar', 'czf', "$version.tar.gz", $version) == 0 or die 'tar failed';
}

is system($^X, $script, 'perl-5.28.3.tar.gz', './perl-5.28.4.tar.gz'), 0,
    'process both relative paths';
for my $version (qw(perl-5.28.3 perl-5.28.4)) {
    open my $out, '-|', 'tar', 'xOf', "$version.tar.gz", "$version/ext/GDBM_File/t/fatal.t" or die $!;
    is do { local $/; <$out> }, $data, "$version has the complete test";
    close $out or die 'tar failed';
}
chdir $cwd or die $!;
done_testing;
