package Net::Async::Zitadel::ErrorText;

# ABSTRACT: What of a request and its answer goes into an error

use strict;
use warnings;

our $VERSION = '0.002';

# Form and JSON fields of a request whose values are secrets.
my @FORM_SECRETS = qw(
    client_secret token access_token refresh_token id_token assertion
    client_assertion password code code_verifier subject_token actor_token
    device_code
);

sub form_secrets {
    my (%form) = @_;
    return grep { defined && !ref } @form{@FORM_SECRETS};
}

sub body_secrets {
    my ($data) = @_;
    my @secrets;
    if (ref $data eq 'HASH') {
        for my $key (keys %$data) {
            my $value = $data->{$key};
            if (ref $value) { push @secrets, body_secrets($value) }
            elsif ($key =~ /(?:secret|password|privateKey|assertion)\z|\Atoken\z/i) {
                push @secrets, $value;
            }
        }
    }
    elsif (ref $data eq 'ARRAY') {
        push @secrets, map { body_secrets($_) } @$data;
    }
    return @secrets;
}

my %HTML = ( '&' => 'amp', '<' => 'lt', '>' => 'gt', '"' => 'quot', "'" => '#39' );
my %JSON = ( "\n" => 'n', "\r" => 'r', "\t" => 't', '"' => '"', '\\' => '\\', '/' => '/' );

# A pattern for one character of a secret in any form a server can send it
# back: as it is, as UTF-8 bytes, URL-encoded, JSON-escaped or as an HTML
# entity.
sub _char_pattern {
    my ($char) = @_;
    my $ord   = ord $char;
    my $bytes = $char;
    utf8::encode($bytes);

    my @forms = (
        join('', map { sprintf '%%(?i:%02X)', ord } split //, $bytes),
    );
    push @forms, sprintf('%%(?i:%02X)', $ord) if $ord < 256;
    push @forms, '\\\\u(?i:' . sprintf('%04X', $ord) . ')'
        if $char !~ /[A-Za-z0-9]/ && $ord < 65536;
    push @forms, quotemeta('\\' . $JSON{$char}) if exists $JSON{$char};
    push @forms, quotemeta('&' . $HTML{$char} . ';') if exists $HTML{$char};
    push @forms, '\\+' if $char eq ' ';
    push @forms, quotemeta($bytes), quotemeta($char);
    return '(?:' . join('|', @forms) . ')';
}

sub redact {
    my ($text, @secrets) = @_;
    return $text if !defined $text || ref $text;
    for my $secret (sort { length $b <=> length $a } grep { defined && length } @secrets) {
        my $pattern = join '', map { _char_pattern($_) } split //, $secret;
        $text =~ s/$pattern/[redacted]/g;
    }
    return $text;
}

# What is said about a body that must not be quoted: a successful answer can
# hold tokens and client secrets.
sub summary {
    my ($response, $body) = @_;
    my $type = eval { $response->header('Content-Type') };
    $type = 'unknown' unless defined $type;
    $type =~ s/\s*;.*//s;
    return $response->status_line . ', Content-Type ' . $type
        . ', length ' . length($body // '');
}

1;

__END__

=head1 DESCRIPTION

Internal helpers of L<Net::Async::Zitadel>. A successful answer that is not JSON is
described by status, content type and length. An error answer is quoted with
the secrets of the request replaced by C<[redacted]>.

=cut
