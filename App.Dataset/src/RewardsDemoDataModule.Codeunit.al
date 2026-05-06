namespace MBS.RewardsExtended.Dataset;

using Microsoft.DemoTool;

/// <summary>
/// Implements the Contoso Demo Data Module interface for the MBS Customer Rewards module.
/// Orchestrates data creation by delegating to MBS Rewards Demo Data Helper.
/// Data layers run in order: Setup → Master → Transactional.
/// </summary>
codeunit 50041 "MBS Rewards Demo Data Module" implements "Contoso Demo Data Module"
{
    /// <summary>No configuration page is provided for this module.</summary>
    procedure RunConfigurationPage()
    var
        ContosoRewards: Codeunit "MBS Rewards Demo Data Helper";
    begin
        ContosoRewards.RunConfigurationPage();
    end;

    /// <summary>
    /// Declares a dependency on Common Module so the Contoso tool ensures foundation
    /// data (customers, posting groups) is generated before the rewards master data.
    /// </summary>
    procedure GetDependencies() Dependencies: List of [Enum "Contoso Demo Data Module"]
    begin
        Dependencies.Add(Enum::"Contoso Demo Data Module"::"Common Module");
    end;

    /// <summary>
    /// Setup layer: activates Customer Rewards and seeds the three reward level tiers.
    /// </summary>
    procedure CreateSetupData()
    var
        ContosoRewards: Codeunit "MBS Rewards Demo Data Helper";
    begin
        ContosoRewards.CreateActivation();
        ContosoRewards.CreateRewardLevels();
    end;

    /// <summary>
    /// Master layer: creates or updates four demo customers with pre-seeded reward points.
    /// </summary>
    procedure CreateMasterData()
    var
        ContosoRewards: Codeunit "MBS Rewards Demo Data Helper";
    begin
        ContosoRewards.CreateDemoCustomers();
    end;

    /// <summary>
    /// Transactional layer: releases two sample sales orders to demonstrate live point awarding.
    /// </summary>
    procedure CreateTransactionalData()
    var
        ContosoRewards: Codeunit "MBS Rewards Demo Data Helper";
    begin
        ContosoRewards.CreateSampleSalesOrders();
    end;

    /// <summary>No historical data is seeded by this module.</summary>
    procedure CreateHistoricalData()
    begin
    end;
}
