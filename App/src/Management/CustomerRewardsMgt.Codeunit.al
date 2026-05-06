namespace MBS.RewardsExtended.Management;

using MBS.RewardsExtended.Activation;
using MBS.RewardsExtended.Setup;
using MBS.RewardsExtended.RewardLevels;
using MBS.RewardsExtended.Wizard;
using Microsoft.Sales.Customer;
using Microsoft.Sales.Document;

/// <summary>
/// Encapsulates the core logic for the Customer Rewards extension.
/// Uses an integration event pattern so tests can mock the activation server call.
/// </summary>
codeunit 50002 "MBS Customer Rewards Mgt."
{
    var
        DummySuccessResponseTxt: Label '{"ActivationResponse": "Success"}', Locked = true;
        NoRewardLevelTxt: Label 'NONE', Locked = true;

    /// <summary>
    /// Returns true if Customer Rewards is currently activated with a valid, non-expired code.
    /// </summary>
    procedure IsCustomerRewardsActivated(): Boolean
    var
        ActivationCodeInfo: Record "MBS Activation Code Info";
    begin
        if not ActivationCodeInfo.FindFirst() then
            exit(false);

        exit(
            (ActivationCodeInfo."Date Activated" <= Today()) and
            (Today() <= ActivationCodeInfo."Expiration Date")
        );
    end;

    /// <summary>
    /// Opens the Customer Rewards Assisted Setup Wizard as a modal dialog.
    /// </summary>
    procedure OpenCustomerRewardsWizard()
    var
        CustomerRewardsWizard: Page "MBS Customer Rewards Wizard";
    begin
        CustomerRewardsWizard.RunModal();
    end;

    /// <summary>
    /// Opens the Reward Levels list page.
    /// </summary>
    procedure OpenRewardsLevelPage()
    var
        RewardsLevelPage: Page "MBS Rewards Level List";
    begin
        RewardsLevelPage.Run();
    end;

    /// <summary>
    /// Returns the reward level text corresponding to the given number of reward points.
    /// Returns 'NONE' when no levels are defined or no level threshold is met.
    /// </summary>
    procedure GetRewardLevel(RewardPoints: Integer) RewardLevelTxt: Text
    var
        RewardLevel: Record "MBS Reward Level";
    begin
        RewardLevelTxt := NoRewardLevelTxt;

        if RewardLevel.IsEmpty() then
            exit;

        RewardLevel.SetRange("Minimum Reward Points", 0, RewardPoints);
        RewardLevel.SetCurrentKey("Minimum Reward Points");
        if not RewardLevel.FindLast() then
            exit;

        RewardLevelTxt := RewardLevel.Level;
    end;

    /// <summary>
    /// Validates the activation code against the external service (via event),
    /// then checks whether the code was recorded as valid.
    /// </summary>
    procedure ActivateCustomerRewards(ActivationCode: Text): Boolean
    var
        ActivationCodeInfo: Record "MBS Activation Code Info";
    begin
        OnGetActivationCodeStatusFromServer(ActivationCode);
        exit(ActivationCodeInfo.Get(ActivationCode));
    end;

    /// <summary>
    /// Published event raised when the activation code needs to be validated.
    /// Subscribers (including the default one and mocks) respond by inserting
    /// an Activation Code Info record on success.
    /// </summary>
    [IntegrationEvent(false, false)]
    procedure OnGetActivationCodeStatusFromServer(ActivationCode: Text)
    begin
    end;

    /// <summary>
    /// Default subscriber that validates the activation code via HTTP.
    /// Exits silently when a mock codeunit is registered in the setup table.
    /// </summary>
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"MBS Customer Rewards Mgt.", OnGetActivationCodeStatusFromServer, '', false, false)]
    local procedure OnGetActivationCodeStatusFromServerSubscriber(ActivationCode: Text)
    var
        ActivationCodeInfo: Record "MBS Activation Code Info";
        JsonResponse: JsonToken;
        Result: JsonToken;
        ResponseText: Text;
    begin
        if not CanHandle() then
            exit;

        if not GetHttpResponse(ActivationCode, ResponseText) then
            exit;

        JsonResponse.ReadFrom(ResponseText);
        if not JsonResponse.SelectToken('ActivationResponse', Result) then
            exit;

        if Result.AsValue().AsText() <> 'Success' then
            exit;

        if ActivationCodeInfo.FindFirst() then
            ActivationCodeInfo.Delete();

        ActivationCodeInfo.Init();
        ActivationCodeInfo."Activation Code" := ActivationCode;
        ActivationCodeInfo."Date Activated" := Today();
        ActivationCodeInfo."Expiration Date" := CalcDate('<1Y>', Today());
        ActivationCodeInfo.Insert();
    end;

    /// <summary>
    /// Subscriber that awards one reward point to the customer when a sales order is released.
    /// </summary>
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnAfterReleaseSalesDoc', '', false, false)]
    local procedure OnAfterReleaseSalesDocSubscriber(var SalesHeader: Record "Sales Header"; PreviewMode: Boolean; LinesWereModified: Boolean)
    var
        Customer: Record Customer;
    begin
        if SalesHeader.Status <> SalesHeader.Status::Released then
            exit;

        if not Customer.Get(SalesHeader."Sell-to Customer No.") then
            exit;

        Customer."MBS Reward Points" += 1;
        Customer.Modify();
    end;

    /// <summary>
    /// Simulates an HTTP call to an external service for activation code validation.
    /// In a real extension this would make an actual HTTP request.
    /// </summary>
    local procedure GetHttpResponse(ActivationCode: Text; var ResponseText: Text): Boolean
    begin
        if ActivationCode = '' then
            exit(false);

        ResponseText := DummySuccessResponseTxt;
        exit(true);
    end;

    /// <summary>
    /// Returns true when this codeunit (not a mock) should handle activation events.
    /// </summary>
    local procedure CanHandle(): Boolean
    var
        CustomerRewardsSetup: Record "MBS Customer Rewards Setup";
    begin
        if CustomerRewardsSetup.Get() then
            exit(CustomerRewardsSetup."Cust. Rewards Mgt. CU ID" = Codeunit::"MBS Customer Rewards Mgt.");
        exit(false);
    end;
}
