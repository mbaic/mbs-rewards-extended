namespace MBS.RewardsExtended.Activation;

/// <summary>
/// Stores the activation code and its validity period for the Customer Rewards extension.
/// A valid, non-expired record in this table means the extension is activated.
/// </summary>
table 50002 "MBS Activation Code Info"
{
    Caption = 'Activation Code Information';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Activation Code"; Text[14])
        {
            Caption = 'Activation Code';
            ToolTip = 'Specifies the 14-character code used to activate Customer Rewards.';
        }
        field(2; "Date Activated"; Date)
        {
            Caption = 'Date Activated';
            ToolTip = 'Specifies the date Customer Rewards was activated.';
        }
        field(3; "Expiration Date"; Date)
        {
            Caption = 'Expiration Date';
            ToolTip = 'Specifies the date the Customer Rewards activation expires.';
        }
    }

    keys
    {
        key(PK; "Activation Code")
        {
            Clustered = true;
        }
    }
}
