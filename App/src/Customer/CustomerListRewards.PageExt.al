namespace MBS.RewardsExtended.Customer;

using Microsoft.Sales.Customer;
using MBS.RewardsExtended.Management;

/// <summary>
/// Extends the Customer List page with a Reward Levels action.
/// Opens the Reward Levels list. Initial setup is available via Assisted Setup.
/// </summary>
pageextension 50000 "MBS Customer List Rewards" extends "Customer List"
{
    actions
    {
        addfirst("&Customer")
        {
            action("Reward Levels")
            {
                ApplicationArea = All;
                Caption = 'Reward Levels';
                Image = CustomerRating;
                ToolTip = 'Specifies the action to open the Reward Levels list. Use Assisted Setup to activate Customer Rewards if not yet configured.';

                trigger OnAction()
                begin
                    CustomerRewardsMgt.OpenRewardsLevelPage();
                end;
            }
        }
    }

    var
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
}
