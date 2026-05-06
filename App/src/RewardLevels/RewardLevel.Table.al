namespace MBS.RewardsExtended.RewardLevels;

/// <summary>
/// Stores the reward level tiers and their minimum required reward points.
/// Customers are assigned the highest tier whose minimum points they meet.
/// </summary>
table 50001 "MBS Reward Level"
{
    Caption = 'Reward Level';
    DataClassification = CustomerContent;
    DrillDownPageId = "MBS Rewards Level List";
    LookupPageId = "MBS Rewards Level List";

    fields
    {
        field(1; Level; Text[20])
        {
            Caption = 'Level';
            NotBlank = true;
            ToolTip = 'Specifies the reward level name, for example BRONZE, SILVER, or GOLD.';
        }
        field(2; "Minimum Reward Points"; Integer)
        {
            BlankZero = true;
            Caption = 'Minimum Reward Points';
            MinValue = 0;
            NotBlank = true;
            ToolTip = 'Specifies the minimum number of reward points a customer must accumulate to reach this level.';

            trigger OnValidate()
            var
                RewardLevel: Record "MBS Reward Level";
                DuplicatePointsErr: Label 'Minimum Reward Points must be unique across all reward levels.';
            begin
                RewardLevel.SetRange("Minimum Reward Points", Rec."Minimum Reward Points");
                RewardLevel.SetFilter(Level, '<>%1', Rec.Level);
                if RewardLevel.FindFirst() then
                    Error(DuplicatePointsErr);
            end;
        }
    }

    keys
    {
        key(PK; Level)
        {
            Clustered = true;
        }
        key(MinRewardPoints; "Minimum Reward Points") { }
    }

    trigger OnInsert()
    begin
        Rec.Validate("Minimum Reward Points");
    end;

    trigger OnModify()
    begin
        Rec.Validate("Minimum Reward Points");
    end;
}
