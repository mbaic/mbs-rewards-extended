namespace MBS.RewardsExtended.Test;

using MBS.RewardsExtended.Activation;
using MBS.RewardsExtended.Setup;
using MBS.RewardsExtended.RewardLevels;
using MBS.RewardsExtended.Management;
using MBS.RewardsExtended.Install;
using MBS.RewardsExtended.Wizard;
using Microsoft.Sales.Customer;
using System.TestLibraries.Utilities;

/// <summary>
/// Test codeunit for the MBS Customer Rewards Extended extension.
/// Covers: activation, reward level assignment, wizard page navigation,
/// customer card and list page extensions.
/// Tests use a mock subscriber to avoid real HTTP calls.
/// </summary>
codeunit 99901 "MBS Customer Rewards Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
    end;

    // ─────────────────────────────────────────────────────────────────────────
    // IsCustomerRewardsActivated Tests
    // ─────────────────────────────────────────────────────────────────────────

    [Test]
    procedure IsActivatedNoActivationRecordReturnsFalseTest()
    var
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
    begin
        // [SCENARIO] IsCustomerRewardsActivated returns false when no activation record exists.

        // [GIVEN] A clean state with no activation records
        Initialize();

        // [WHEN] IsCustomerRewardsActivated is called
        // [THEN] Result is false
        Assert.IsFalse(CustomerRewardsMgt.IsCustomerRewardsActivated(), 'Should not be activated without activation record.');
    end;

    [Test]
    procedure IsActivatedExpiredActivationReturnsFalseTest()
    var
        ActivationCodeInfo: Record "MBS Activation Code Info";
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
    begin
        // [SCENARIO] IsCustomerRewardsActivated returns false when the activation code is expired.

        // [GIVEN] An expired activation record
        Initialize();
        ActivationCodeInfo.Init();
        ActivationCodeInfo."Activation Code" := 'EXPIREDCODE123';
        ActivationCodeInfo."Date Activated" := CalcDate('<-2Y>', Today());
        ActivationCodeInfo."Expiration Date" := CalcDate('<-1Y>', Today());
        ActivationCodeInfo.Insert();

        // [WHEN] IsCustomerRewardsActivated is called
        // [THEN] Result is false
        Assert.IsFalse(CustomerRewardsMgt.IsCustomerRewardsActivated(), 'Expired activation should return false.');
    end;

    [Test]
    procedure IsActivatedValidActivationReturnsTrueTest()
    var
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
    begin
        // [SCENARIO] IsCustomerRewardsActivated returns true after a successful activation.

        // [GIVEN] Customer Rewards is activated via mock
        Initialize();
        ActivateWithMock(true);

        // [WHEN] IsCustomerRewardsActivated is called
        // [THEN] Result is true
        Assert.IsTrue(CustomerRewardsMgt.IsCustomerRewardsActivated(), 'Should be activated after successful activation.');
    end;

    // ─────────────────────────────────────────────────────────────────────────
    // ActivateCustomerRewards Tests
    // ─────────────────────────────────────────────────────────────────────────

    [Test]
    procedure ActivateBlankCodeThrowsErrorTest()
    var
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
    begin
        // [SCENARIO] Activating with a blank code from the wizard raises an error.

        // [GIVEN] Clean state
        Initialize();

        // [WHEN] Wizard ActionActivate is triggered with a blank code
        // [THEN] Error is raised (tested via wizard page interaction)
        asserterror ActivateViaWizard('');

        Assert.ExpectedError('Activation code cannot be blank');
    end;

    [Test]
    procedure ActivateWrongLengthCodeThrowsErrorTest()
    var
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
    begin
        // [SCENARIO] Activating with a code that is not 14 characters raises an error.

        // [GIVEN] Clean state
        Initialize();

        // [WHEN] Wizard ActionActivate is triggered with an 8-character code
        // [THEN] Error is raised
        asserterror ActivateViaWizard('TOOSHORT');

        Assert.ExpectedError('Activation code must have 14 digits');
    end;

    [Test]
    procedure ActivateCorrectCodeMockSuccessActivatesTest()
    var
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
    begin
        // [SCENARIO] Activating with a 14-character code succeeds when mock returns success.

        // [GIVEN] Mock configured for success
        Initialize();
        MockCustomerRewardsMgt.MockActivationWithSuccess(true);

        // [WHEN] ActivateCustomerRewards is called
        // [THEN] Returns true and extension is activated
        Assert.IsTrue(CustomerRewardsMgt.ActivateCustomerRewards('ABCDE12345678F'), 'Activation should succeed with mock success.');
        Assert.IsTrue(CustomerRewardsMgt.IsCustomerRewardsActivated(), 'Extension should be activated after successful activation.');
    end;

    [Test]
    procedure ActivateCorrectCodeMockFailureNotActivatedTest()
    var
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
    begin
        // [SCENARIO] Activating with a 14-character code fails when mock returns failure.

        // [GIVEN] Mock configured for failure
        Initialize();
        MockCustomerRewardsMgt.MockActivationWithSuccess(false);

        // [WHEN] ActivateCustomerRewards is called
        // [THEN] Returns false and extension is not activated
        Assert.IsFalse(CustomerRewardsMgt.ActivateCustomerRewards('ABCDE12345678F'), 'Activation should fail with mock failure.');
        Assert.IsFalse(CustomerRewardsMgt.IsCustomerRewardsActivated(), 'Extension should not be activated after failed activation.');
    end;

    // ─────────────────────────────────────────────────────────────────────────
    // GetRewardLevel Tests
    // ─────────────────────────────────────────────────────────────────────────

    [Test]
    procedure GetRewardLevelNoLevelsDefinedReturnsNoneTest()
    var
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
        RewardLevel: Text;
    begin
        // [SCENARIO] GetRewardLevel returns 'NONE' when no reward levels are defined.

        // [GIVEN] No reward levels
        Initialize();

        // [WHEN] GetRewardLevel is called
        RewardLevel := CustomerRewardsMgt.GetRewardLevel(1000);

        // [THEN] 'NONE' is returned
        Assert.AreEqual('NONE', RewardLevel, 'Expected NONE when no levels defined.');
    end;

    [Test]
    procedure GetRewardLevelPointsBelowLowestThresholdReturnsNoneTest()
    var
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
        RewardLevel: Text;
    begin
        // [SCENARIO] GetRewardLevel returns 'NONE' when points are less than the lowest threshold.

        // [GIVEN] Levels defined: BRONZE=1, SILVER=5, GOLD=10
        Initialize();
        CreateRewardLevels();

        // [WHEN] GetRewardLevel is called with 0 points
        RewardLevel := CustomerRewardsMgt.GetRewardLevel(0);

        // [THEN] 'NONE' is returned
        Assert.AreEqual('NONE', RewardLevel, 'Expected NONE for 0 points.');
    end;

    [Test]
    procedure GetRewardLevelPointsAtBronzeThresholdReturnsBronzeTest()
    var
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
        RewardLevel: Text;
    begin
        // [SCENARIO] GetRewardLevel returns 'BRONZE' at the bronze threshold.

        // [GIVEN] Levels defined: BRONZE=1, SILVER=5, GOLD=10
        Initialize();
        CreateRewardLevels();

        // [WHEN] GetRewardLevel is called with 1 point
        RewardLevel := CustomerRewardsMgt.GetRewardLevel(1);

        // [THEN] 'BRONZE' is returned
        Assert.AreEqual('BRONZE', RewardLevel, 'Expected BRONZE at 1 point.');
    end;

    [Test]
    procedure GetRewardLevelPointsAtSilverThresholdReturnsSilverTest()
    var
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
        RewardLevel: Text;
    begin
        // [SCENARIO] GetRewardLevel returns 'SILVER' at the silver threshold.

        // [GIVEN] Levels defined: BRONZE=1, SILVER=5, GOLD=10
        Initialize();
        CreateRewardLevels();

        // [WHEN] GetRewardLevel is called with 5 points
        RewardLevel := CustomerRewardsMgt.GetRewardLevel(5);

        // [THEN] 'SILVER' is returned
        Assert.AreEqual('SILVER', RewardLevel, 'Expected SILVER at 5 points.');
    end;

    [Test]
    procedure GetRewardLevelPointsAboveGoldThresholdReturnsGoldTest()
    var
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
        RewardLevel: Text;
    begin
        // [SCENARIO] GetRewardLevel returns 'GOLD' when points exceed all thresholds.

        // [GIVEN] Levels defined: BRONZE=1, SILVER=5, GOLD=10
        Initialize();
        CreateRewardLevels();

        // [WHEN] GetRewardLevel is called with 15 points
        RewardLevel := CustomerRewardsMgt.GetRewardLevel(15);

        // [THEN] 'GOLD' is returned
        Assert.AreEqual('GOLD', RewardLevel, 'Expected GOLD above 10 points.');
    end;

    // ─────────────────────────────────────────────────────────────────────────
    // Reward Level Table Validation Tests
    // ─────────────────────────────────────────────────────────────────────────

    [Test]
    procedure RewardLevelDuplicateMinPointsThrowsErrorTest()
    var
        RewardLevel1: Record "MBS Reward Level";
        RewardLevel2: Record "MBS Reward Level";
    begin
        // [SCENARIO] Inserting a reward level with duplicate minimum points raises an error.

        // [GIVEN] A reward level with 5 minimum points
        Initialize();
        RewardLevel1.Init();
        RewardLevel1.Level := 'SILVER';
        RewardLevel1."Minimum Reward Points" := 5;
        RewardLevel1.Insert(true);

        // [WHEN] Another level with the same minimum points is inserted
        // [THEN] An error is raised
        RewardLevel2.Init();
        RewardLevel2.Level := 'OTHER';
        RewardLevel2."Minimum Reward Points" := 5;
        asserterror RewardLevel2.Insert(true);
        Assert.ExpectedError('Minimum Reward Points must be unique');
    end;

    // ─────────────────────────────────────────────────────────────────────────
    // Customer Card Page Extension Tests
    // ─────────────────────────────────────────────────────────────────────────

    [Test]
    procedure CustomerCardRewardFieldsAreVisibleAndReadOnlyTest()
    var
        TestCustomer: Record Customer;
        CustomerCard: TestPage "Customer Card";
    begin
        // [SCENARIO] The Customer Card shows RewardLevel and RewardPoints as visible and non-editable.

        // [GIVEN] A customer exists and rewards is activated
        Initialize();
        ActivateWithMock(true);
        LibraryCustomer_CreateCustomer(TestCustomer);

        // [WHEN] The Customer Card is opened
        CustomerCard.OpenView();
        CustomerCard.GoToRecord(TestCustomer);

        // [THEN] RewardLevel and RewardPoints are visible and not editable
        Assert.IsTrue(CustomerCard.RewardLevel.Visible(), 'RewardLevel field must be visible on Customer Card.');
        Assert.IsFalse(CustomerCard.RewardLevel.Editable(), 'RewardLevel field must not be editable.');
        Assert.IsTrue(CustomerCard.RewardPoints.Visible(), 'RewardPoints field must be visible on Customer Card.');
        Assert.IsFalse(CustomerCard.RewardPoints.Editable(), 'RewardPoints field must not be editable.');

        CustomerCard.Close();
    end;

    [Test]
    procedure CustomerCardCustomerWith5PointsShowsSilverLevelTest()
    var
        TestCustomer: Record Customer;
        CustomerCard: TestPage "Customer Card";
    begin
        // [SCENARIO] A customer with 5 reward points displays SILVER on the Customer Card.

        // [GIVEN] A customer with 5 reward points and standard reward levels
        Initialize();
        ActivateWithMock(true);
        CreateRewardLevels();
        LibraryCustomer_CreateCustomer(TestCustomer);
        TestCustomer."MBS Reward Points" := 5;
        TestCustomer.Modify();

        // [WHEN] The Customer Card is opened
        CustomerCard.OpenView();
        CustomerCard.GoToRecord(TestCustomer);

        // [THEN] RewardLevel shows SILVER
        Assert.AreEqual('SILVER', CustomerCard.RewardLevel.Value(), 'Customer with 5 points should show SILVER.');

        CustomerCard.Close();
    end;

    // ─────────────────────────────────────────────────────────────────────────
    // Customer List Page Extension Tests
    // ─────────────────────────────────────────────────────────────────────────

    [Test]
    procedure CustomerListRewardLevelsActionIsVisibleTest()
    var
        CustomerList: TestPage "Customer List";
    begin
        // [SCENARIO] The Reward Levels action is visible on the Customer List page.

        // [GIVEN] Any state
        Initialize();

        // [WHEN] Customer List is opened
        CustomerList.OpenView();

        // [THEN] "Reward Levels" action is visible
        Assert.IsTrue(CustomerList."Reward Levels".Visible(), '"Reward Levels" action must be visible on Customer List.');

        CustomerList.Close();
    end;

    // ─────────────────────────────────────────────────────────────────────────
    // Rewards Level List Page Tests
    // ─────────────────────────────────────────────────────────────────────────

    [Test]
    procedure RewardsLevelListNotActivatedOpensWithErrorTest()
    var
        RewardsLevelList: TestPage "MBS Rewards Level List";
    begin
        // [SCENARIO] Opening the Rewards Level List when not activated raises an error.

        // [GIVEN] Customer Rewards is not activated
        Initialize();

        // [WHEN] The Rewards Level List page is opened
        // [THEN] An error is raised from OnOpenPage
        asserterror RewardsLevelList.OpenView();
        Assert.ExpectedError('Customer Rewards is not activated');
    end;

    [Test]
    procedure RewardsLevelListActivatedOpensSuccessfullyTest()
    var
        RewardsLevelList: TestPage "MBS Rewards Level List";
    begin
        // [SCENARIO] Opening the Rewards Level List when activated is successful.

        // [GIVEN] Customer Rewards is activated and levels exist
        Initialize();
        ActivateWithMock(true);
        CreateRewardLevels();

        // [WHEN] The Rewards Level List is opened
        RewardsLevelList.OpenView();

        // [THEN] Page opens without error
        Assert.IsTrue(RewardsLevelList.First(), 'Rewards Level List should have records.');

        RewardsLevelList.Close();
    end;

    // ─────────────────────────────────────────────────────────────────────────
    // Wizard Page Tests
    // ─────────────────────────────────────────────────────────────────────────

    [Test]
    procedure WizardOpenPageShowsFirstPageTest()
    var
        Wizard: TestPage "MBS Customer Rewards Wizard";
    begin
        // [SCENARIO] Opening the wizard shows the first page with correct control states.

        // [GIVEN] Wizard is opened fresh
        Initialize();

        // [WHEN] Wizard is opened
        Wizard.OpenNew();

        // [THEN] Enable feature checkbox is visible, Next is disabled (not yet accepted)
        Assert.IsTrue(Wizard.EnableFeature.Visible(), 'EnableFeature control must be visible on first step.');
        Assert.IsFalse(Wizard.ActionNext.Enabled(), 'ActionNext must be disabled before accepting terms.');
        Assert.IsFalse(Wizard.ActionBack.Enabled(), 'ActionBack must be disabled on the first step.');

        Wizard.Close();
    end;

    [Test]
    procedure WizardAcceptTermsAndNavigateShowsSecondPageTest()
    var
        Wizard: TestPage "MBS Customer Rewards Wizard";
    begin
        // [SCENARIO] Accepting terms and clicking Next moves to the activation step.

        // [GIVEN] Wizard is on the first page
        Initialize();
        Wizard.OpenNew();

        // [WHEN] Terms are accepted and Next is clicked
        Wizard.EnableFeature.SetValue(true);
        Wizard.ActionNext.Invoke();

        // [THEN] Activation code field is visible
        Assert.IsTrue(Wizard.Activationcode.Visible(), 'Activationcode control must be visible on second step.');
        Assert.IsTrue(Wizard.ActionActivate.Enabled(), 'ActionActivate must be enabled on the second step.');

        Wizard.Close();
    end;

    [Test]
    procedure WizardActivateWithCorrectCodeShowsFinalPageTest()
    var
        Wizard: TestPage "MBS Customer Rewards Wizard";
    begin
        // [SCENARIO] Entering a valid 14-character code and clicking Activate moves to the final step.

        // [GIVEN] Wizard is on the second page with mock success
        Initialize();
        MockCustomerRewardsMgt.MockActivationWithSuccess(true);

        Wizard.OpenNew();
        Wizard.EnableFeature.SetValue(true);
        Wizard.ActionNext.Invoke();

        // [WHEN] A valid code is entered and Activate is clicked
        Wizard.Activationcode.SetValue('ABCDE12345678F');
        Wizard.ActionActivate.Invoke();

        // [THEN] Finish button is enabled
        Assert.IsTrue(Wizard.ActionFinish.Enabled(), 'ActionFinish must be enabled on the final step.');

        Wizard.Close();
    end;

    // ─────────────────────────────────────────────────────────────────────────
    // Install Logic Tests
    // ─────────────────────────────────────────────────────────────────────────

    [Test]
    procedure InstallSetDefaultCodeunitSetupRecordExistsTest()
    var
        CustomerRewardsSetup: Record "MBS Customer Rewards Setup";
        CustomerRewardsInstall: Codeunit "MBS Customer Rewards Install";
    begin
        // [SCENARIO] Running install logic creates a setup record with the default codeunit ID.

        // [GIVEN] No setup record
        CustomerRewardsSetup.DeleteAll();

        // [WHEN] SetDefaultCustomerRewardsMgtCodeunit is called
        CustomerRewardsInstall.SetDefaultCustomerRewardsMgtCodeunit();

        // [THEN] Setup record exists with the correct codeunit ID
        Assert.IsTrue(CustomerRewardsSetup.Get(), 'Setup record must exist after install.');
        Assert.AreEqual(
            Codeunit::"MBS Customer Rewards Mgt.",
            CustomerRewardsSetup."Cust. Rewards Mgt. CU ID",
            'Default codeunit ID must match MBS Customer Rewards Ext. Mgt.');
    end;

    // ─────────────────────────────────────────────────────────────────────────
    // Helpers
    // ─────────────────────────────────────────────────────────────────────────

    local procedure Initialize()
    var
        Customer: Record Customer;
        ActivationCodeInfo: Record "MBS Activation Code Info";
        RewardLevel: Record "MBS Reward Level";
    begin
        Customer.ModifyAll(Customer."MBS Reward Points", 0);
        ActivationCodeInfo.DeleteAll();
        RewardLevel.DeleteAll();

        UnbindSubscription(MockCustomerRewardsMgt);
        BindSubscription(MockCustomerRewardsMgt);
        MockCustomerRewardsMgt.Setup();
        MockCustomerRewardsMgt.MockActivationWithSuccess(false);
    end;

    local procedure ActivateWithMock(Success: Boolean)
    var
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
    begin
        MockCustomerRewardsMgt.MockActivationWithSuccess(Success);
        CustomerRewardsMgt.ActivateCustomerRewards('ABCDE12345678F');
    end;

    local procedure ActivateViaWizard(ActivationCode: Text)
    var
        Wizard: TestPage "MBS Customer Rewards Wizard";
    begin
        Wizard.OpenEdit();
        Wizard.EnableFeature.SetValue(true);
        Wizard.ActionNext.Invoke();
        Wizard.Activationcode.SetValue(ActivationCode);
        Wizard.ActionActivate.Invoke();
        Wizard.Close();
    end;

    local procedure CreateRewardLevels()
    var
        BronzeLevel: Record "MBS Reward Level";
        GoldLevel: Record "MBS Reward Level";
        SilverLevel: Record "MBS Reward Level";
    begin
        BronzeLevel.Init();
        BronzeLevel.Level := 'BRONZE';
        BronzeLevel."Minimum Reward Points" := 1;
        BronzeLevel.Insert();

        SilverLevel.Init();
        SilverLevel.Level := 'SILVER';
        SilverLevel."Minimum Reward Points" := 5;
        SilverLevel.Insert();

        GoldLevel.Init();
        GoldLevel.Level := 'GOLD';
        GoldLevel."Minimum Reward Points" := 10;
        GoldLevel.Insert();
    end;

    local procedure LibraryCustomer_CreateCustomer(var Customer: Record Customer)
    begin
        Customer.Init();
        Customer."No." := '';
        Customer.Insert(true);
    end;

    var
        Assert: Codeunit "Library Assert";
        MockCustomerRewardsMgt: Codeunit "MBS Mock Rewards Mgt.";
}
