namespace MBS.RewardsExtended.Customer;

using Microsoft.Sales.Customer;
using MBS.RewardsExtended.Management;

/// <summary>
/// Extends the Customer Card page with read-only Reward Level and Reward Points fields.
/// The Reward Level is computed from the customer's current point total on each record load.
/// </summary>
pageextension 50001 "MBS Customer Card Rewards" extends "Customer Card"
{
    layout
    {
        addafter(Name)
        {
            field(RewardLevel; RewardLevel)
            {
                ApplicationArea = All;
                Caption = 'Reward Level';
                Editable = false;
                ToolTip = 'Specifies the reward level assigned to this customer based on their accumulated reward points.';
            }
            field(RewardPoints; Rec."MBS Reward Points")
            {
                ApplicationArea = All;
                BlankZero = true;
                Caption = 'Reward Points';
                Editable = false;
                ToolTip = 'Specifies the total number of reward points the customer has accrued from released sales orders.';
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
    begin
        RewardLevel := CustomerRewardsMgt.GetRewardLevel(Rec."MBS Reward Points");
    end;

    var
        RewardLevel: Text;
}
