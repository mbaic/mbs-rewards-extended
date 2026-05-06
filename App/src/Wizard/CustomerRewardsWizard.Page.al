namespace MBS.RewardsExtended.Wizard;

using System.Environment.Configuration;
using MBS.RewardsExtended.Management;

/// <summary>
/// Assisted Setup wizard for activating the Customer Rewards extension.
/// Guides the user through accepting terms, entering an activation code,
/// and opening the Reward Levels list on completion.
/// </summary>
page 50001 "MBS Customer Rewards Wizard"
{
    ApplicationArea = All;
    Caption = 'Customer Rewards Assisted Setup Guide';
    PageType = NavigatePage;

    layout
    {
        area(content)
        {
            group(FirstPage)
            {
                Caption = '';
                Visible = FirstPageVisible;

                group(Welcome)
                {
                    Caption = 'Welcome';
                    Visible = FirstPageVisible;

                    group(Introduction)
                    {
                        Caption = '';
                        InstructionalText = 'This Customer Rewards extension enables you to create reward tiers for customers. Customers earn one point per released sales order and are automatically assigned the highest tier they qualify for.';
                        Visible = FirstPageVisible;

                        field(Spacer1; '')
                        {
                            ApplicationArea = All;
                            Editable = false;
                            MultiLine = true;
                            ShowCaption = false;
                        }
                    }

                    group(TermsGroup)
                    {
                        Caption = 'Terms of Use';
                        Visible = FirstPageVisible;

                        group(TermsText)
                        {
                            Caption = '';
                            InstructionalText = 'By enabling the Customer Rewards extension, you agree that reward points data will be stored in your Business Central tenant.';
                            Visible = FirstPageVisible;
                        }
                    }

                    group(AcceptTerms)
                    {
                        Caption = '';

                        field(EnableFeature; EnableCustomerRewards)
                        {
                            ApplicationArea = All;
                            Caption = 'I understand and accept these terms.';
                            Editable = true;
                            MultiLine = true;

                            trigger OnValidate()
                            begin
                                ShowFirstPage();
                            end;
                        }
                    }
                }
            }

            group(SecondPage)
            {
                Caption = '';
                Visible = SecondPageVisible;

                group(ActivationGroup)
                {
                    Caption = 'Activation';
                    Visible = SecondPageVisible;

                    field(Spacer2; '')
                    {
                        ApplicationArea = All;
                        Editable = false;
                        MultiLine = true;
                        ShowCaption = false;
                    }

                    group(ActivationMessage)
                    {
                        Caption = '';
                        InstructionalText = 'Enter your 14-digit activation code to continue. Any 14 alphanumeric characters are valid for this sample extension.';
                        Visible = SecondPageVisible;

                        field(Activationcode; ActivationCode)
                        {
                            ApplicationArea = All;
                            Editable = true;
                            ShowCaption = false;
                            ToolTip = 'Specifies the 14-character activation code for Customer Rewards.';
                        }
                    }
                }
            }

            group(FinalPage)
            {
                Caption = '';
                Visible = FinalPageVisible;

                group(ActivationDone)
                {
                    Caption = 'You''re done!';
                    Visible = FinalPageVisible;

                    group(DoneMessage)
                    {
                        Caption = '';
                        InstructionalText = 'Customer Rewards is now active. Click Finish to set up your reward levels.';
                        Visible = FinalPageVisible;
                    }
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ActionBack)
            {
                ApplicationArea = All;
                Caption = 'Back';
                Enabled = BackEnabled;
                Image = PreviousRecord;
                InFooterBar = true;
                Visible = BackEnabled;

                trigger OnAction()
                begin
                    NextStep(true);
                end;
            }

            action(ActionNext)
            {
                ApplicationArea = All;
                Caption = 'Next';
                Enabled = NextEnabled;
                Image = NextRecord;
                InFooterBar = true;
                Visible = NextEnabled;

                trigger OnAction()
                begin
                    NextStep(false);
                end;
            }

            action(ActionActivate)
            {
                ApplicationArea = All;
                Caption = 'Activate';
                Enabled = ActivateEnabled;
                Image = Approve;
                InFooterBar = true;
                Visible = ActivateEnabled;

                trigger OnAction()
                var
                    CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
                    ActivationFailedErr: Label 'Activation failed. Please check the activtion code you entered.';
                    BlankCodeErr: Label 'Activation code cannot be blank.';
                    InvalidLengthErr: Label 'Activation code must have 14 digits.';
                begin
                    if ActivationCode = '' then
                        Error(BlankCodeErr);

                    if StrLen(ActivationCode) <> 14 then
                        Error(InvalidLengthErr);

                    if CustomerRewardsMgt.ActivateCustomerRewards(ActivationCode) then
                        NextStep(false)
                    else
                        Error(ActivationFailedErr);
                end;
            }

            action(ActionFinish)
            {
                ApplicationArea = All;
                Caption = 'Finish';
                Enabled = FinalPageVisible;
                Image = Approve;
                InFooterBar = true;

                trigger OnAction()
                begin
                    FinishAndEnableCustomerRewards();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Step := Step::First;
        EnableControls();
    end;

    local procedure EnableControls()
    begin
        ResetControls();

        case Step of
            Step::First:
                ShowFirstPage();
            Step::Second:
                ShowSecondPage();
            Step::Finish:
                ShowFinalPage();
        end;
    end;

    local procedure NextStep(Backwards: Boolean)
    begin
        if Backwards then
            Step := Step - 1
        else
            Step := Step + 1;
        EnableControls();
    end;

    local procedure FinishAndEnableCustomerRewards()
    var
        GuidedExperience: Codeunit "Guided Experience";
        CustomerRewardsMgt: Codeunit "MBS Customer Rewards Mgt.";
    begin
        GuidedExperience.CompleteAssistedSetup(ObjectType::Page, Page::"MBS Customer Rewards Wizard");
        CurrPage.Close();
        CustomerRewardsMgt.OpenRewardsLevelPage();
    end;

    local procedure ShowFirstPage()
    begin
        FirstPageVisible := true;
        SecondPageVisible := false;
        FinalPageVisible := false;
        BackEnabled := false;
        NextEnabled := EnableCustomerRewards;
        ActivateEnabled := false;
        FinishEnabled := false;
    end;

    local procedure ShowSecondPage()
    begin
        FirstPageVisible := false;
        SecondPageVisible := true;
        FinalPageVisible := false;
        BackEnabled := true;
        NextEnabled := false;
        ActivateEnabled := true;
        FinishEnabled := false;
    end;

    local procedure ShowFinalPage()
    begin
        FinalPageVisible := true;
        FirstPageVisible := false;
        SecondPageVisible := false;
        BackEnabled := true;
        NextEnabled := false;
        ActivateEnabled := false;
        FinishEnabled := true;
    end;

    local procedure ResetControls()
    begin
        FinishEnabled := true;
        BackEnabled := true;
        NextEnabled := true;
        ActivateEnabled := true;
        FirstPageVisible := false;
        SecondPageVisible := false;
        FinalPageVisible := false;
    end;

    var
        ActivateEnabled: Boolean;
        BackEnabled: Boolean;
        EnableCustomerRewards: Boolean;
        FinalPageVisible: Boolean;
        FinishEnabled: Boolean;
        FirstPageVisible: Boolean;
        NextEnabled: Boolean;
        SecondPageVisible: Boolean;
        Step: Option First,Second,Finish;
        ActivationCode: Text;
}
