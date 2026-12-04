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

done_testing;
