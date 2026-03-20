#!perl

use strict;
use warnings;

use Test::More tests => 7;
use HTTP::Tiny;
use IO::Socket::INET;

# Just make sure timeout is handled correctly as a constructor param,
# and that it works as expected as an "attribute".

my $default = 60;

{
    my $ua = HTTP::Tiny->new();
    is $ua->timeout, $default, 'default timeout is as expected';
}

{
    my $ua = HTTP::Tiny->new(timeout => 10);
    is $ua->timeout, 10, 'timeout is handled as a constructor param';
}

{
    my $ua = HTTP::Tiny->new(timeout => 0);
    is $ua->timeout, 0, 'constructor arg of timeout=0 is passed through';
}

{
    my $ua = HTTP::Tiny->new(timeout => undef);
    is $ua->timeout, $default, 'constructor arg of timeout=undef is ignored';
}

{
    my $ua = HTTP::Tiny->new();
    $ua->timeout(15);
    is $ua->timeout, 15, 'timeout works as expected as a r/w attribute';
}

# Test that request_deadline is set on the handle and caps _do_timeout
{
    my $handle = bless {
        timeout => 60,
        request_deadline => time - 1, # deadline already passed
        fh => IO::Socket::INET->new(
            Listen => 1,
            LocalAddr => '127.0.0.1',
            Proto => 'tcp',
        ),
    }, 'HTTP::Tiny::Handle';

    my $result = $handle->can_read(60);
    is $result, 0, 'can_read returns 0 when request deadline has passed';
}

{
    my $handle = bless {
        timeout => 60,
        request_deadline => time - 1, # deadline already passed
        fh => IO::Socket::INET->new(
            Listen => 1,
            LocalAddr => '127.0.0.1',
            Proto => 'tcp',
        ),
    }, 'HTTP::Tiny::Handle';

    my $result = $handle->can_write(60);
    is $result, 0, 'can_write returns 0 when request deadline has passed';
}

