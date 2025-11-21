package Chat;
use warnings;
use strict;
use Moo;
use Scalar::Util qw(weaken);
use Message;
use JSON::XS;
extends 'Base';

has id => (is => 'ro', required => 1);
has admins => (is => 'rw', required => 1);
has participants => (is => 'rw', required => 1);
has messages => (is => 'rw', default => sub { [] });

sub serialize {
    my ($self) = @_;

    return {
        id            => $self->id,
        admins        => [map { $_ } keys %{$self->admins}],
        participants  => [map { $_->serialize } values %{$self->participants}],
        messages      => [map { $_->serialize } @{$self->messages}],
    };
}

sub deserialize {
    my ($class, $state) = @_;

    my $messenger = $class->messenger;

    return $class->new(
        id            => $state->{id},
        admins        => {map { $_ => undef } @{$state->{admins}}},
        participants  => {map { $_->{id} => $messenger->get_user($_->{id}) } @{$state->{participants}}},
        messages      => [map { Message->deserialize($_) } @{$state->{messages}}],
    );
}

sub add_user {
    my ($self, $candidate) = @_;

    die __PACKAGE__ . ": field candidate required" unless defined $candidate;

    $self->participants->{$candidate} = $self->messenger->get_user($candidate);

    return 1;
}

sub delete_user {
    my ($self, $remover, $candidate) = @_;

    die __PACKAGE__ . ": field remover required" unless defined $remover;
    die __PACKAGE__ . ": field candidate required" unless defined $candidate;
    die __PACKAGE__ . ": field remover must be admin" unless $remover == $candidate || exists $self->admins->{$remover};

    delete $self->participants->{$candidate};
    delete $self->admins->{$candidate};

    return 1;
}

sub set_user_admin {
    my ($self, $setter, $candidate) = @_;

    die __PACKAGE__ . ": field setter required" unless defined $setter;
    die __PACKAGE__ . ": field setter must be admin" unless exists $self->admins->{$setter};
    die __PACKAGE__ . ": field candidate required" unless defined $candidate;
    die __PACKAGE__ . ": no such user in chat" unless exists $self->participants->{$candidate};

    $self->admins->{$candidate} = undef;

    return 1;
}

sub add_message {
    my ($self, $message) = @_;

    die __PACKAGE__ . ": field message required" unless defined $message;

    push @{$self->messages}, $message;

    return 1;
}

sub participant_left {
    my ($self, $participant) = @_;

    delete $self->admins->{$participant};
    delete $self->participants->{$participant};
    
    return 1;
}

sub count_messages {
    my ($self) = @_;
    
    return 0 + @{$self->messages};
}

1;

