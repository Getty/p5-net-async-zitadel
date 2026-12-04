#!/usr/bin/env perl
use strict;
use warnings;

use Test::More;
use FindBin;
use Path::Tiny;

my $cpanfile = path($FindBin::Bin)->parent->child('cpanfile');
plan skip_all => 'no cpanfile next to t/' unless $cpanfile->exists;
my $text = $cpanfile->slurp_utf8;

# lib/ uses the defined-or operator, which arrived in perl 5.10; an older
# perl has to decline the install instead of failing to compile the modules.
my ($perl) = $text =~ /^\s*requires\s+'perl',\s*'([^']+)'/m;
ok defined $perl, 'cpanfile declares the minimum perl';
cmp_ok $perl // 0, '>=', 5.010,
    'minimum perl is at least 5.010, the defined-or operator lib/ uses';

# t/10-integration.t runs subtests without a plan of their own; the implicit
# done_testing() there arrived in Test::More 0.96. perl 5.10.1 ships 0.92
# without subtest(), perl 5.12 ships 0.94 where such a subtest fails.
my ($test_more) = $text =~ /^\s*requires\s+'Test::More',\s*'([^']+)'/m;
cmp_ok $test_more // 0, '>=', 0.96,
    'cpanfile asks for Test::More 0.96, the first with subtests without a plan';

done_testing;
