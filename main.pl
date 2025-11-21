#!usr/bin/perl

use warnings;
use strict;
use DDP;
use Scalar::Util qw(weaken);
use lib::abs 'lib';
use Messenger;

my $cl = Messenger->new();

$cl->add_user("a");
$cl->add_user("b");
$cl->add_user("c");

my $usr1 = $cl->get_user(1);
my $usr2 = $cl->get_user(2);
my $usr3 = $cl->get_user(3);

$cl->add_chat($usr1->id);
$cl->add_chat($usr2->id);
$cl->add_chat($usr3->id);

my $chat1 = $cl->get_chat(1);
my $chat2 = $cl->get_chat(2);
my $chat3 = $cl->get_chat(3);

$usr1->write_message($chat1->id, 'Hi, empty chat');
$usr2->write_message($chat2->id, 'Hi, empty chat');
$usr3->write_message($chat3->id, 'Hi, empty chat');

$usr1->invite_user($chat1->id, $usr2->id);
$usr1->invite_user($chat1->id, $usr3->id);

$usr1->remove_user($chat1->id, $usr3->id);

my $raw_state = $cl->serialize;

my $messenger_2 = Messenger->new($raw_state);
