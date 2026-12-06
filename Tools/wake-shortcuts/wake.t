# Copyright © 2026 Turing Software, LLC
# SPDX-License-Identifier: Apache-2.0

use strict;
use warnings;
use FindBin;
use IO::Select;
use IO::Socket::INET;
use Socket qw(inet_aton pack_sockaddr_in);
use Test::More;

require "$FindBin::Bin/wake.pl";

my $packet = magic_packet("02:ab:cd:01:23:45\n");
my $expected = ("\xff" x 6) . (pack('H*', '02abcd012345') x 16);
is($packet, $expected, 'wake header and sixteen copies of the target address');
is(magic_packet('02-AB-CD-01-23-45'), $packet, 'capital letters and dashes');
for my $bad ('', '02:ab:cd', '02:ab:cd:01:23:45:67', '02-ab:cd:01:23:45',
             '01:ab:cd:01:23:45', '00:00:00:00:00:00', '02:ab:cd:01:23:45 junk') {
    eval { magic_packet($bad) };
    ok($@, 'rejects an invalid or non-individual target');
}

my $receiver = IO::Socket::INET->new(LocalAddr => '127.0.0.1', LocalPort => 0, Proto => 'udp')
    or BAIL_OUT("Cannot open loopback receiver: $!");
send_packet($packet, pack_sockaddr_in($receiver->sockport, inet_aton('127.0.0.1')));
ok(IO::Select->new($receiver)->can_read(2), 'relay sends to loopback') or BAIL_OUT('No datagram');
$receiver->recv(my $received, 512);
is(length($received), 102, 'wake datagram is 102 bytes');
is($received, $expected, 'received the complete wake request');
done_testing();
