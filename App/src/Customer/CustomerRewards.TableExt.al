namespace MBS.RewardsExtended.Customer;

using Microsoft.Sales.Customer;

/// <summary>
/// Extends the Customer table with a RewardPoints field to track
/// the total number of reward points accrued by the customer.
/// </summary>
tableextension 50000 "MBS Customer Rewards" extends Customer
{
    fields
    {
        field(50000; "MBS Reward Points"; Integer)
        {
            Caption = 'Reward Points';
            DataClassification = CustomerContent;
            MinValue = 0;
            ToolTip = 'Specifies the total number of reward points the customer has accrued.';
        }
    }
}
