# --
# Kernel/System/Ticket/Event/UnlockAfterEmail.pm - Event module to unlock ticket after email
# Copyright (C) 2025 Mario Enache.
# Znuny (https://www.znuny.org) is a trademark of Znuny GmbH.
# --
# This software comes with ABSOLUTELY NO WARRANTY. For details, see
# the enclosed file COPYING for license information (AGPL). If you
# did not receive this file, see http://www.gnu.org/licenses/agpl.txt.
# --

package Kernel::System::Ticket::Event::UnlockAfterEmail;

use strict;
use warnings;

our @ObjectDependencies = (
    'Kernel::System::Ticket',
    'Kernel::System::Ticket::Article',
    'Kernel::System::Log',
);

sub new {
    my ( $Type, %Param ) = @_;
    return bless {}, $Type;
}

sub Run {
    my ( $Self, %Param ) = @_;

    return if !$Param{Data}->{TicketID};
    return if !$Param{Data}->{ArticleID};

    my $ArticleObject = $Kernel::OM->Get('Kernel::System::Ticket::Article');

    my @ArticleList = $ArticleObject->ArticleList(
        TicketID  => $Param{Data}->{TicketID},
        ArticleID => $Param{Data}->{ArticleID},
    );

    return 1 if !@ArticleList;

    my $ArticleBackend = $ArticleObject->BackendForArticle( %{ $ArticleList[0] } );

    my %Article = $ArticleBackend->ArticleGet(
        TicketID  => $Param{Data}->{TicketID},
        ArticleID => $Param{Data}->{ArticleID},
    );

    return 1 if !%Article;
    return 1 if $Article{SenderType} ne 'agent';

    my $TicketObject = $Kernel::OM->Get('Kernel::System::Ticket');

    $TicketObject->TicketLockSet(
        TicketID => $Param{Data}->{TicketID},
        Lock     => 'unlock',
        UserID   => $Param{UserID} || 1,
    );

    return 1;
}

1;
