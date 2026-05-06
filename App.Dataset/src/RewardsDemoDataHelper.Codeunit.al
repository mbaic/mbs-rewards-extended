namespace MBS.RewardsExtended.Dataset;

using MBS.RewardsExtended.Management;
using MBS.RewardsExtended.Install;
using MBS.RewardsExtended.RewardLevels;
using Microsoft.Sales.Customer;
using Microsoft.Sales.Document;
using Microsoft.Inventory.Item;

/// <summary>
/// Contains the actual record-creation logic for the MBS Customer Rewards demo dataset.
/// All procedures are idempotent: running the dataset twice does not create duplicates.
/// </summary>
codeunit 50042 "MBS Rewards Demo Data Helper"
{
    // ========================================================================
    // Configuration Page Layer
    // ========================================================================
    procedure RunConfigurationPage()
    var
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
    begin
        CustomerRewardsMgt.OpenRewardsLevelPage();
    end;

    // =========================================================================
    // Setup Layer
    // =========================================================================

    /// <summary>
    /// Activates Customer Rewards using the standard activation flow.
    /// Ensures the setup record points to the real handler before activating,
    /// matching what the Assisted Setup wizard and the test infrastructure do.
    /// Skipped if the extension is already activated.
    /// </summary>
    procedure CreateActivation()
    var
        CustomerRewardsInstall: Codeunit "MBS Customer Rewards Install";
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
    begin
        // Guarantee the setup table points to the real handler so the activation
        // event subscriber's CanHandle() check passes and activation succeeds.
        CustomerRewardsInstall.SetDefaultCustomerRewardsMgtCodeunit();

        if CustomerRewardsMgt.IsCustomerRewardsActivated() then
            exit;

        CustomerRewardsMgt.ActivateCustomerRewards('DEMO00000000AB');
    end;

    /// <summary>
    /// Inserts the three standard reward level tiers.
    /// Each call is guarded by Get() so re-running is safe.
    /// </summary>
    procedure CreateRewardLevels()
    begin
        InsertRewardLevel('BRONZE', 1);
        InsertRewardLevel('SILVER', 5);
        InsertRewardLevel('GOLD', 10);
    end;

    local procedure InsertRewardLevel(Level: Text[20]; MinPoints: Integer)
    var
        RewardLevel: Record "MBS Reward Level";
    begin
        if RewardLevel.Get(Level) then
            exit;

        RewardLevel.Init();
        RewardLevel.Level := Level;
        RewardLevel."Minimum Reward Points" := MinPoints;
        RewardLevel.Insert();
    end;

    // =========================================================================
    // Master Layer
    // =========================================================================

    /// <summary>
    /// Creates or updates four demo customers, each with a pre-seeded reward point
    /// balance that places them in a distinct reward tier.
    /// </summary>
    procedure CreateDemoCustomers()
    begin
        UpsertDemoCustomer('DEMOC-001', 'Contoso Demo - Starter', 0);
        UpsertDemoCustomer('DEMOC-002', 'Contoso Demo - Bronze', 3);
        UpsertDemoCustomer('DEMOC-003', 'Contoso Demo - Silver', 7);
        UpsertDemoCustomer('DEMOC-004', 'Contoso Demo - Gold', 12);
    end;

    /// <summary>
    /// Creates the customer if it does not exist, then sets Name and RewardPoints.
    /// New customers inherit posting groups from the first existing customer that has
    /// them set, so they are valid for sales order creation in the transactional layer.
    /// </summary>
    local procedure UpsertDemoCustomer(No: Code[20]; Name: Text[100]; Points: Integer)
    var
        Customer: Record Customer;
        TemplateCustomer: Record Customer;
    begin
        if not Customer.Get(No) then begin
            Customer.Init();
            Customer."No." := No;

            // Inherit posting groups from any fully configured customer so that
            // this demo customer can be used in the transactional layer.
            TemplateCustomer.SetFilter("Gen. Bus. Posting Group", '<>%1', '');
            TemplateCustomer.SetFilter("Customer Posting Group", '<>%1', '');
            if TemplateCustomer.FindFirst() then begin
                Customer."Gen. Bus. Posting Group" := TemplateCustomer."Gen. Bus. Posting Group";
                Customer."VAT Bus. Posting Group" := TemplateCustomer."VAT Bus. Posting Group";
                Customer."Customer Posting Group" := TemplateCustomer."Customer Posting Group";
                Customer."Payment Terms Code" := TemplateCustomer."Payment Terms Code";
            end;

            Customer.Insert(true);
        end;

        Customer.Name := Name;
        Customer."MBS Reward Points" := Points;
        Customer.Modify();
    end;

    // =========================================================================
    // Transactional Layer
    // =========================================================================

    /// <summary>
    /// Creates and releases one sales order each for DEMOC-001 and DEMOC-002.
    /// Each released order triggers the OnAfterReleaseSalesDoc subscriber in
    /// MBS Customer Rewards Ext. Mgt., awarding +1 reward point to the customer.
    /// Skipped silently if no suitable inventory item exists.
    /// </summary>
    procedure CreateSampleSalesOrders()
    var
        ItemNo: Code[20];
    begin
        ItemNo := FindItemNo();
        if ItemNo = '' then
            exit;

        CreateAndReleaseSalesOrder('DEMOC-001', ItemNo);
        CreateAndReleaseSalesOrder('DEMOC-002', ItemNo);
    end;

    /// <summary>
    /// Creates a single-line sales order for the given customer and item, then releases it.
    /// Skipped if the customer does not have the required posting groups.
    /// </summary>
    local procedure CreateAndReleaseSalesOrder(CustomerNo: Code[20]; ItemNo: Code[20])
    var
        Customer: Record Customer;
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        ReleaseSalesDoc: Codeunit "Release Sales Document";
    begin
        // Guard: customer must have posting groups to avoid posting errors
        if not Customer.Get(CustomerNo) then
            exit;
        if (Customer."Gen. Bus. Posting Group" = '') or (Customer."Customer Posting Group" = '') then
            exit;

        SalesHeader.Init();
        SalesHeader."Document Type" := SalesHeader."Document Type"::Order;
        SalesHeader.Insert(true);

        SalesHeader.Validate("Sell-to Customer No.", CustomerNo);
        SalesHeader.Modify(true);

        SalesLine.Init();
        SalesLine."Document Type" := SalesHeader."Document Type";
        SalesLine."Document No." := SalesHeader."No.";
        SalesLine."Line No." := 10000;
        SalesLine.Validate(SalesLine.Type, SalesLine.Type::Item);
        SalesLine.Validate(SalesLine."No.", ItemNo);
        SalesLine.Validate(SalesLine.Quantity, 1);
        SalesLine.Insert(true);

        ReleaseSalesDoc.Run(SalesHeader);
    end;

    // =========================================================================
    // Private helpers
    // =========================================================================

    /// <summary>Returns the first non-blocked inventory item found in the company.</summary>
    local procedure FindItemNo(): Code[20]
    var
        Item: Record Item;
    begin
        Item.SetRange(Item.Type, Item.Type::Inventory);
        Item.SetRange(Item.Blocked, false);
        if Item.FindFirst() then
            exit(Item."No.");
        exit('');
    end;
}
