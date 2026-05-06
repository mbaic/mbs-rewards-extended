namespace MBS.RewardsExtended.Install;

using System.Environment.Configuration;
using System.Globalization;
using System.Media;
using MBS.RewardsExtended.Wizard;

/// <summary>
/// Registers the Customer Rewards Wizard in the Assisted Setup list
/// so users can reach it from the standard Business Central Assisted Setup page.
/// </summary>
codeunit 50001 "MBS Rewards Assisted Setup"
{
    Access = Internal;

    var
        SetupCaptionLbl: Label 'Set up Customer Rewards';
        SetupDescriptionLbl: Label 'Configure the Customer Rewards extension with a step-by-step wizard.';

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Guided Experience", 'OnRegisterAssistedSetup', '', false, false)]
    local procedure RegisterCustomerRewardsAssistedSetup()
    var
        GuidedExperience: Codeunit "Guided Experience";
        Language: Codeunit Language;
        CurrentLanguage: Integer;
    begin
        CurrentLanguage := GlobalLanguage();
        GlobalLanguage(Language.GetDefaultApplicationLanguageId());

        GuidedExperience.InsertAssistedSetup(
            SetupCaptionLbl,
            SetupCaptionLbl,
            SetupDescriptionLbl,
            5,
            ObjectType::Page,
            Page::"MBS Customer Rewards Wizard",
            Enum::"Assisted Setup Group"::Extensions,
            '',
            Enum::"Video Category"::Uncategorized,
            '');

        GlobalLanguage(CurrentLanguage);
    end;
}
