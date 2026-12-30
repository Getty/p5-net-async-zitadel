package Net::Async::Zitadel::Error::Network;

# ABSTRACT: Raised when an HTTP request fails at the transport level

our $VERSION = '0.003';

use Moo;
extends 'Net::Async::Zitadel::Error';
use namespace::clean;

1;

__END__

=head1 DESCRIPTION

Subclass of L<Net::Async::Zitadel::Error>. The failure of a L<Future> when a
request never reached a server: the connection was refused, the name did not
resolve, the TLS handshake failed or the request timed out, and when the answer
was cut short. A discovery document or a JWKS that cannot be fetched is
reported this way as well.
Inherits the C<message> attribute and stringification overload from the base
class.

=head1 SEE ALSO

L<Net::Async::Zitadel::Error>

=cut
