namespace MBS.RewardsExtended.Setup;

/// <summary>
/// Singleton setup table that stores the codeunit ID used to handle Customer Rewards
/// activation events. This indirection allows tests to substitute a mock codeunit.
/// </summary>
table 50000 "MBS Customer Rewards Setup"
{
    Caption = 'Customer Rewards Management Setup';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(2; "Cust. Rewards Mgt. CU ID"; Integer)
        {
            Caption = 'Customer Rewards Mgt. Codeunit ID';
            ToolTip = 'Specifies the codeunit responsible for handling Customer Rewards activation events.';
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}
