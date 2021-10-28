#include <iostream>

#include <cuda_runtime.h>
#include <device_launch_parameters.h>

#include <lcs.h>

using namespace std;

int main()
{
    TextsArray textsArray;
    textsArray.size = 5;
    textsArray.lengths = (size_t *)calloc(textsArray.size, sizeof(size_t));
    textsArray.texts = (wchar_t **)calloc(textsArray.size, sizeof(wchar_t *));
    textsArray.texts[0] = (wchar_t *)L" Agent: No Power Issue Solution: ***CNX PS LOG***\n\n\n\n\n\nCx called in and told that computer is not getting powered on.\nDid hard Reset No Go.\nCx is not at her place she will right us an email whenever she is back to the town.\n\nIssue: No Power Issue \nCFS (date): 11/12/2020\nVDI and Accurate ( PPN,APN and BTTR) and udpate in SFDC: Done : 05:00 P.M. to 06:00 P.M.CST\nTake Consent for sending SMS (Onsite & POS not applicable for Depot): Done\nDid agent update Primary Contact Type = Mobile and Area Code on SMS opted cases: Done\nDid RE Check the Parts In BO (More Than 15 Business Days) and set expectations accordingly: Done\nDid RE explain about CIDAR  and applicable charges: Done\nDid the agent check for VPKRS ( Verified for damaged Plastic, Keyboard, Rubber foot and scratches ) and set expectations: Done\nDid the agent educate customer on how check DPS status? Or dispatch Tracking: Done\n\nCheck for secondary issues or any historical issues\nAgent informed about TAT for dispatch: Done\nEducate about the Email Lifeline: Done\nOnsite :Inform about  Customer Field Scheduling (CFS) option on email: Done \nOnsite :Update the 5 good lines on DPS: Done\n\"For Mobo DPS\n1. Please check if HDD is integrated into the Mobo Ex ( Insp 3195,XPS7290-2in1) \n2. Check if customer knows if the BIT locker was enabled.\"\n\nWarranty: PS\n\nLast case status : NA \n\nCPCL : NA \n\nHeat check :\n\nCustomer Status: Cool \n\nResolution status : Unresolved\n\nNext action : DSP \n\nEmail education : Done\n\n\n\n....................................................................................\n\n#BeginGuidedResolutionLogging \nDid a hard reset resolve the issue? No.\nDid the system experience physical damage before the issue occurred? No.\nAre there any signs of power? No.\nSLN Number SLN297606.\nR1-Guided Resolution recommends to replace Motherboard.\nDid a KB article solve the issue? No.\nStart Timestamp Thu Nov 05 17:42:53 CST 2020.\nEnd Timestamp Thu Nov 05 17:49:16 CST 2020.\nDoes the battery LED light up amber when M-BIST is run? Yes - M-BIST Failed.\nSelect the system model  Inspiron 5502.\nSecurity key:MjA3.\n#EndGuidedResolutionLogging\n.................................................................................\n#BeginGuidedResolution2.0Logging\nstart_time_utc: 2020-11-11 01:43:54 |\nsession_id: 2309edb0-2393-11eb-8b18-cd3c6591242f |\nlanguage: EN |\nasst_id: 7B9T663 |\nlob_desc: Inspiron Notebooks |\nbrand_desc: INSPIRON 5502 |\nfmly_desc: N5MKB15TGLD1FBTX |\nRepeat SR Num: 1042386299 |\nSymptom Description: No Power Issue |\nSymptom Description Original: No Power Issue  |\nKeywords: no, power, issue |\nNext Best Action Recommendations:\nPerform The Following Action: Perform Hard Reset |\nFeedback: NO |\nFollow Guided Path: No Power Laptop |\nFeedback: YES |\nRepeat Parts Dispatched:  |\nend_time_utc: 2020-11-11 01:44:20 |\n#EndGuidedResolution2.0Logging Notes: Issue: No Power \nTS Steps: Hard Reset, Reseting Cables No Go\nePSA Status: Unable to Initiate\nResolution: Replace Mobo\nBTTR: 05:00 P.M. to 06:00 P.M. CST\nHDD Re-image/Replace";
    textsArray.texts[1] = (wchar_t *)L"fefeqewfqw1";
    textsArray.texts[2] = (wchar_t *)L"164612fqeqfqw";
    textsArray.texts[3] = (wchar_t *)L"164612fqeqfqw";
    textsArray.texts[4] = (wchar_t *)L"164612fqeqfqw";
    for (size_t i = 0; i < textsArray.size; i++)
    {
        textsArray.lengths[i] = wcslen(textsArray.texts[i]);

        printf("Idx: %ld, length: %ld, text: %ls\n", i, textsArray.lengths[i],
               textsArray.texts[i]);
    }
    textsArray = drop_repeat(textsArray, 50, 3);
    for (size_t i = 0; i < textsArray.size; i++)
    {
        textsArray.lengths[i] = wcslen(textsArray.texts[i]);

        printf("Idx: %ld, length: %ld, text: %ls\n", i, textsArray.lengths[i],
               textsArray.texts[i]);
    }

    return 0;
}
