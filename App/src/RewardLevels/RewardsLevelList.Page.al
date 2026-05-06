namespace MBS.RewardsExtended.RewardLevels;

using MBS.RewardsExtended.Management;

/// <summary>
/// List page for viewing and managing reward levels.
/// Only accessible when Customer Rewards is activated.
/// </summary>
page 50000 "MBS Rewards Level List"
{
    ApplicationArea = All;
    Caption = 'Reward Levels';
    PageType = List;
    SourceTable = "MBS Reward Level";
    SourceTableView = sorting("Minimum Reward Points") order(ascending);
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(Level; Rec.Level)
                {
                    ApplicationArea = All;
                }
                field("Minimum Reward Points"; Rec."Minimum Reward Points")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
        NotActivatedErr: Label 'Customer Rewards is not activated';
    begin
        if not CustomerRewardsMgt.IsCustomerRewardsActivated() then
            Error(NotActivatedErr);
    end;
}
