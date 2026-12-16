# Visual Studio Administrative Templates

This repository contains the administrative templates for the Visual Studio family of products.

These templates define what Visual Studio functionality can be centrally managed by group policy.

[![Build Status](https://devdiv.visualstudio.com/DevDiv/_apis/build/status/microsoft.Visual-Studio-Administrative-Templates?branchName=main)](https://devdiv.visualstudio.com/DevDiv/_build/latest?definitionId=16847&branchName=main)

## Testing locally

On Windows, you can test locally by leveraging the Windows Local Group Policy Editor:

![Local Group Policy Editor](images/gpeditor.png)

### Step 1: Download the templates or download the latest release

- Clone or fork the repository 
- Browse the files until you find the applicable .admx file
- Download the latest release
  - [https://www.microsoft.com/en-us/download/104405](https://www.microsoft.com/en-us/download/104405)
- Install the application to insert the templates directly into the Windows policy definitions folder

### Step 2: Insert downloaded templates into the Windows policy definitions folder

- Open File Explorer and navigate to the **Policydefinitions** folder:
   > C:\Windows\PolicyDefinitions
- Copy the desired .admx file into this location
   > C:\Windows\PolicyDefinitions\en-US
- Navigate into the applicable language folder next to the .admx file selected in Step 1
- Copy the .adml file into the respective **Policydefinitions** folder

### Step 3: Test using the Local Group Policy Editor
- Open the Windows Local Group Policy Editor
- Navigate to the **Administrative Templates > Microsoft Visual Studio** node
- Apply the desired policy changes to Visual Studio
- Ensure the new group policy changes are applied to the respective product's path:
   
   > Computer\HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\VisualStudio\
- Restart your Visual Studio instance to pickup the new policy changes

**Note:** Depending on your company's policy, you might need to to force a group policy update via **gpupdate.exe** to apply changes

## SQL Server Management Studio policies

The shared package also includes independent SSMS templates:
[SSMS.admx](settingFiles/admx/SSMS.admx) and
[en-US/SSMS.adml](settingFiles/admx/en-US/SSMS.adml).
These templates don't depend on the Visual Studio template or require SSMS or Visual Studio on the management computer.

- **Local policy:** Copy the ADMX file to `%SystemRoot%\PolicyDefinitions` and the ADML file to its matching language subfolder, then open `gpedit.msc`.
- **Domain policy:** Deploy the same files and language subfolders to the domain Central Store. Use Group Policy Management to configure and link the Group Policy Object (GPO). Managed endpoints don't need a local copy of the templates to enforce the policy.

Under **Computer Configuration > Administrative Templates > Microsoft SQL Server Management Studio > Copilot**, administrators can turn off:

- All GitHub Copilot functionality, including signed-in and signed-out BYOK.
- Copilot for Individual, while retaining otherwise-eligible Business and Enterprise use.
- Copilot Agent Mode, while retaining otherwise-permitted read-only Ask and completions.
- MCP integration in every Copilot mode, including built-in and user-configured MCP servers.
- BYOK without GitHub sign-in, without itself blocking otherwise-permitted signed-in BYOK.

These policies write separate `REG_DWORD` values under the native 64-bit machine key
`HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\SQL Server Management Studio\Copilot`.
They don't change Visual Studio policy values.
Enabled writes `1`, Disabled writes `0`, and Not Configured removes the policy value.
Disabled and Not Configured don't grant access or override licensing, user choices, or other restrictions.
The master policy takes precedence without erasing the individual feature policies.
Policies apply to every user and policy-aware SSMS instance on the machine, including different versions, channels, and experimental instances.

After a change, refresh Group Policy on the endpoint, verify the resulting machine policy values, and restart every SSMS instance.
To roll back, set the policy to **Not Configured**, refresh Group Policy, and restart SSMS. Deleting the template files alone doesn't clear configured policies.

Installing templates doesn't add enforcement to an older SSMS build.
Runtime support is targeted for SSMS 22.14; the first supporting build and release availability must be confirmed before deployment.
While initial SSMS translations are pending, the staging script warns for each missing SSMS language file and copies the en-US file into that locale's folder.
Localized files take precedence as they become available. Verify that all translations are present before publishing the localized package.

## Contributing

This project welcomes contributions and suggestions.  Most contributions require you to agree to a
Contributor License Agreement (CLA) declaring that you have the right to, and actually do, grant us
the rights to use your contribution. For details, visit https://cla.opensource.microsoft.com.

When you submit a pull request, a CLA bot will automatically determine whether you need to provide
a CLA and decorate the PR appropriately (e.g., status check, comment). Simply follow the instructions
provided by the bot. You will only need to do this once across all repos using our CLA.

This project has adopted the [Microsoft Open Source Code of Conduct](https://opensource.microsoft.com/codeofconduct/).
For more information see the [Code of Conduct FAQ](https://opensource.microsoft.com/codeofconduct/faq/) or
contact [opencode@microsoft.com](mailto:opencode@microsoft.com) with any additional questions or comments.

## Trademarks

This project may contain trademarks or logos for projects, products, or services. Authorized use of Microsoft 
trademarks or logos is subject to and must follow 
[Microsoft's Trademark & Brand Guidelines](https://www.microsoft.com/en-us/legal/intellectualproperty/trademarks/usage/general).
Use of Microsoft trademarks or logos in modified versions of this project must not cause confusion or imply Microsoft sponsorship.
Any use of third-party trademarks or logos are subject to those third-party's policies.
