namespace MBS.RewardsExtended;

using MBS.RewardsExtended.Activation;
using MBS.RewardsExtended.Setup;
using MBS.RewardsExtended.RewardLevels;
using MBS.RewardsExtended.Management;
using MBS.RewardsExtended.Install;
using MBS.RewardsExtended.Wizard;

/// <summary>
/// Permission set granting all users full access to the Customer Rewards
/// Extended tables, pages, and codeunits.
/// </summary>
permissionset 50000 "MBS All Users"
{
    Access = Internal;
    Assignable = true;
    Caption = 'All Users', Locked = true;

    Permissions =
        tabledata "MBS Reward Level" = RIMD,
        tabledata "MBS Activation Code Info" = RIMD,
        tabledata "MBS Customer Rewards Setup" = RIMD,
        table "MBS Reward Level" = X,
        table "MBS Activation Code Info" = X,
        table "MBS Customer Rewards Setup" = X,
        codeunit "MBS Customer Rewards Install" = X,
        codeunit "MBS Customer Rewards Mgt." = X,
        codeunit "MBS Rewards Assisted Setup" = X,
        page "MBS Customer Rewards Wizard" = X,
        page "MBS Rewards Level List" = X;
}

