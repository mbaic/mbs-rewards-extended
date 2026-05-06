namespace MBS.RewardsExtended.Install;

using MBS.RewardsExtended.Setup;
using MBS.RewardsExtended.Management;

/// <summary>
/// Runs on first install and reinstall of the same version.
/// Sets the default Customer Rewards Ext. Mgt. codeunit in the setup table.
/// </summary>
codeunit 50000 "MBS Customer Rewards Install"
{
    Access = Internal;
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    begin
        SetDefaultCustomerRewardsMgtCodeunit();
    end;

    /// <summary>
    /// Creates (or recreates) the singleton setup record with the default
    /// Customer Rewards Ext. Mgt. codeunit ID.
    /// </summary>
    internal procedure SetDefaultCustomerRewardsMgtCodeunit()
    var
        CustomerRewardsSetup: Record "MBS Customer Rewards Setup";
    begin
        CustomerRewardsSetup.DeleteAll();
        CustomerRewardsSetup.Init();
        CustomerRewardsSetup."Cust. Rewards Mgt. CU ID" := Codeunit::"MBS Customer Rewards Mgt.";
        CustomerRewardsSetup.Insert();
    end;
}
