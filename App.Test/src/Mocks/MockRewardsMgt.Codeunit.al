namespace MBS.RewardsExtended.Test;

using MBS.RewardsExtended.Activation;
using MBS.RewardsExtended.Setup;
using MBS.RewardsExtended.Management;

/// <summary>
/// Mock implementation of the Customer Rewards activation handler.
/// Substitutes the real HTTP call with an in-memory response controlled by tests.
/// Register this codeunit with EventSubscriberInstance = Manual, then call Setup()
/// to redirect activation events to this mock.
/// </summary>
codeunit 99900 "MBS Mock Rewards Mgt."
{
    EventSubscriberInstance = Manual;

    /// <summary>
    /// Registers this mock as the active Customer Rewards handler in the setup table,
    /// so the real codeunit's CanHandle() check returns false and ignores events.
    /// </summary>
    procedure Setup()
    var
        CustomerRewardsSetup: Record "MBS Customer Rewards Setup";
    begin
        CustomerRewardsSetup.DeleteAll();
        CustomerRewardsSetup.Init();
        CustomerRewardsSetup."Cust. Rewards Mgt. CU ID" := Codeunit::"MBS Mock Rewards Mgt.";
        CustomerRewardsSetup.Insert();
    end;

    /// <summary>
    /// Sets the activation response the mock will return for the next activation call.
    /// Call before triggering ActivateCustomerRewards.
    /// </summary>
    procedure MockActivationWithSuccess(ExpectsSuccess: Boolean)
    begin
        MockSuccess := ExpectsSuccess;
    end;

    /// <summary>
    /// Intercepts the OnGetActivationCodeStatusFromServer event.
    /// If MockSuccess is true, inserts a valid activation record.
    /// </summary>
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"MBS Customer Rewards Mgt.", 'OnGetActivationCodeStatusFromServer', '', false, false)]
    local procedure OnGetActivationCodeStatusFromServer(ActivationCode: Text)
    var
        ActivationCodeInfo: Record "MBS Activation Code Info";
    begin
        if not MockSuccess then
            exit;

        if ActivationCodeInfo.FindFirst() then
            ActivationCodeInfo.Delete();

        ActivationCodeInfo.Init();
        ActivationCodeInfo."Activation Code" := ActivationCode;
        ActivationCodeInfo."Date Activated" := Today();
        ActivationCodeInfo."Expiration Date" := CalcDate('<1Y>', Today());
        ActivationCodeInfo.Insert();
    end;

    var
        MockSuccess: Boolean;
}
