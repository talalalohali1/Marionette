#!/usr/bin/perl
# Copyright © 2026 Turing Software, LLC
# SPDX-License-Identifier: Apache-2.0

use strict;
use warnings;
use Socket qw(AF_INET SOCK_DGRAM SOL_SOCKET SO_BROADCAST INADDR_BROADCAST pack_sockaddr_in);

# Shortcuts supplies the target's hardware address as standard input to the awake relay.
sub magic_packet {
    my ($address) = @_;
    $address =~ s/^\s+|\s+$//g;
    die "Enter the target Mac's six-pair Wi-Fi or Ethernet address.\n"
        unless $address =~ /\A[0-9a-f]{2}([:-])[0-9a-f]{2}(?:\1[0-9a-f]{2}){4}\z/i;
    $address =~ tr/:-//d;
    my $hardware = pack('H*', $address);
    die "Choose an individual Mac's interface address.\n"
        if (ord($hardware) & 1) || $hardware eq ("\0" x 6);
    return ("\xff" x 6) . ($hardware x 16);
}

sub send_packet {
    my ($packet, $destination) = @_;
    socket(my $socket, AF_INET, SOCK_DGRAM, 0) or die "Cannot open wake socket: $!\n";
    setsockopt($socket, SOL_SOCKET, SO_BROADCAST, 1) or die "Cannot enable broadcast: $!\n";
    my $written = send($socket, $packet, 0, $destination);
    die "Cannot send wake request: $!\n" unless defined($written) && $written == length($packet);
}

unless (caller) {
    my $address = <STDIN> // '';
    send_packet(magic_packet($address), pack_sockaddr_in(9, INADDR_BROADCAST));
}
1;
