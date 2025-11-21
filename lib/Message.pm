package Message;
use strict;
use warnings;
use Moo;
use JSON::XS;
extends 'Base';

has id          => (is => 'ro', required => 1);
has user        => (is => 'ro', required => 1);
has text        => (is => 'ro', required => 1);

sub serialize {
    my ($self) = @_;

    return {
        id   => $self->id,
        user => $self->user->id,
        text => $self->text,
    };
}

sub deserialize {
    my ($class, $state) = @_;

    return $class->new(
        id   => $state->{id},
        user => $class->messanger->get_user($state->{user}),
        text => $state->{text},
    );
}

1;