package Net::Async::Zitadel::Error::API;

# ABSTRACT: Raised when Zitadel answers with an error or no usable body

our $VERSION = '0.002';

use Moo;
extends 'Net::Async::Zitadel::Error';
use namespace::clean;

=attr http_status

The HTTP status line returned by the server, e.g. C<"400 Bad Request">.

=attr api_message

The reason the server gave, if any: the C<message> field of the JSON error
body of the Management API, the OAuth C<error_description> or C<error> of an
OIDC endpoint, or the start of the body (200 characters, followed by C<...> if
it is longer).

What the client sent in secret is replaced by C<[redacted]>. For a successful
answer that is not JSON it names status, content type and length, never the
body.

=cut

has http_status => ( is => 'ro' );
has api_message => ( is => 'ro' );

1;

__END__

=head1 DESCRIPTION

Subclass of L<Net::Async::Zitadel::Error>. Raised when the Management API or the
C<token>, C<introspect> or C<userinfo> endpoint answers without success, and
when a successful answer has a body that is not JSON. In addition to the
inherited C<message> attribute and stringification overload, it carries
C<http_status> and C<api_message>.

=head1 SEE ALSO

L<Net::Async::Zitadel::Error>

=cut
