package Messanger;

use warnings;
use strict;
use DDP;
use Moo;
use Scalar::Util qw(weaken);
use List::Util qw(max);
use JSON::XS;
use User;
use Chat;
use Message;
use Data::Dumper;

has chats => (is => 'ro');
has users => (is => 'ro');
has next_chat_id => (is => 'rw');
has next_user_id => (is => 'rw');
has _raw_state => (is => 'ro');

sub BUILDARGS {
    my ($class, $raw_state) = @_;

    return defined $raw_state ? {_raw_state => $raw_state} : {};
}

sub BUILD {
    my ($self) = @_;

    my $ref_self = $self;
    weaken($ref_self);
    Base->messanger($ref_self);

    if (my $raw_state = delete $self->{_raw_state}) {
        my $raw_users = $raw_state->{users};
        my %users;
        $self->{users} = \%users;

        for my $user_raw (@{$raw_users}) {
            my $user = User->deserialize($user_raw);
            $users{$user->id} = $user;
        }

        $self->next_user_id(max(0, keys %users) + 1);

        my $raw_chats = $raw_state->{chats};
        my %chats;
        $self->{chats} = \%chats;

        for my $chat_raw (@{$raw_chats}) {
            my $chat = Chat->deserialize($chat_raw);
            $chats{$chat->id} = $chat;
        }

        $self->next_chat_id(max(0, keys %chats) + 1);
    }
    else {
        %$self = (
            chats        => {},
            users        => {},
            next_chat_id => 1,
            next_user_id => 1,
        );
    }
}

sub serialize {
    my ($self) = @_;

    my (@chats, @users);
    my $save = {
        chats => \@chats,
        users => \@users,
        next_chat_id => $self->next_chat_id,
        next_user_id => $self->next_user_id,
    };

    my $chats = $self->chats;

    for my $chat_id (keys %$chats) {
        push @chats, $chats->{$chat_id}->serialize;
    }

    my $users = $self->users;

    for my $user_id (keys %$users) {
        push @users, $users->{$user_id}->serialize;
    }

    return $save;
}

sub add_user {
    my ($self, $name) = @_;

    die __PACKAGE__ . ": field name required" unless defined $name;

    my $user_id = $self->next_user_id;
    $self->next_user_id($user_id + 1);
    my $new_user = User->new(id => $user_id, name => $name);
    $self->users->{$user_id} = $new_user;

    return $new_user;
}

sub get_user {
    my ($self, $id) = @_;

    die __PACKAGE__ . ": no users with such id" unless exists $self->users->{$id // ''};

    return $self->users->{$id};
}

sub add_chat {
    my ($self, $user_created) = @_;

    die __PACKAGE__ . ": field user_created required" unless (defined $user_created);

    my $id = $self->next_chat_id;
    $self->next_chat_id($id + 1);
    my $new_chat = Chat->new(id => $id, admins => {$user_created => undef}, participants => {$user_created => $self->get_user($user_created)});
    $self->chats->{$id} = $new_chat;

    return $new_chat;
}

sub get_chat {
    my ($self, $id) = @_;

    die __PACKAGE__ . ": no chats with such id" unless (exists $self->chats->{$id // ''});

    return $self->chats->{$id};
}

1;

