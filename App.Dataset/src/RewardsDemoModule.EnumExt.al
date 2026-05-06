namespace MBS.RewardsExtended.Dataset;

using Microsoft.DemoTool;

/// <summary>
/// Registers the MBS Customer Rewards data module in the Contoso Demo Data Module enum.
/// The Implementation property points to the codeunit that satisfies the
/// "Contoso Demo Data Module" interface for this module value.
/// </summary>
enumextension 50040 "MBS Rewards Demo Module" extends "Contoso Demo Data Module"
{
    value(50040; "MBS Customer Rewards")
    {
        Caption = 'MBS Customer Rewards';
        Implementation = "Contoso Demo Data Module" = "MBS Rewards Demo Data Module";
    }
}
