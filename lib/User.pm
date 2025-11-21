package User;
use warnings;
use strict;
use Moo;
use JSON::XS;
extends 'Base';

has id    => (is => 'ro', required => 1);
has name  => (is => 'ro', required => 1);
has chats => (is => 'rw', default => sub { {} });

sub serialize {
    my ($self) = @_;

    return {
        id    => $self->id,
        name  => $self->name,
        chats => [map { $_ } keys %{$self->chats}]
    };
}

sub deserialize {
    my ($class, $state) = @_;

    my $messanger = $class->messanger;

    return $class->new(
        id    => $state->{id},
        name  => $state->{name},
        chats => {map { $_ => $messanger->get_chat($_) } @{$state->{chats}}},
    );
}

sub leave_chat {
    my ($self, $chat) = @_;

    delete $self->chats->{$chat};
    $self->messanger->chats->{$chat}->delete_user($self->id, $self->id);

    return 1;
}

sub invite_user {
    my ($self, $chat, $user) = @_;

    die __PACKAGE__ . ": field chat required" unless defined $chat;
    die __PACKAGE__ . ": field user required" unless defined $user;

    $chat = $self->messanger->get_chat($chat);
    $chat->add_user($user);

    return 1;
}

sub remove_user {
    my ($self, $chat, $user) = @_;

    die __PACKAGE__ . ": field chat required" unless defined $chat;
    die __PACKAGE__ . ": field user required" unless defined $user;

    $chat = $self->messanger->get_chat($chat);
    $chat->delete_user($self->id, $user);

    return 1;
}

sub write_message {
    my ($self, $chat, $text) = @_;

    die __PACKAGE__ . ": field chat required" unless defined $chat;
    die __PACKAGE__ . ": field text required" unless defined $text;

    $chat = $self->messanger->get_chat($chat);
    my $message = Message->new(id => $chat->count_messages, user => $self->messanger->get_user($self->id), text => $text);

    push @{$chat->messages}, $message;

    return \$message;
}

1;