    <#
.SYNOPSIS
    Prepares a staging directory for consumption by the BoxStub tool.

.DESCRIPTION
    Prepares a staging directory with the appropriate language directories, ADMX and ADML files 
    for consumption by the BoxStub tool that creates the self-extracting VisualStudioAdminTemplates.exe.

.PARAMETER $ArtifactsDir
    The root artifact directory where the ADMXExtractor build was generated.
    e.g. $ArtifactsDir = $(Build.StagingDirectory)\$(projectName)\

.PARAMETER $IntermediateDropPath
    The artifact directory where the ADMXExtractor build with localized files should be generated.
    e.g. $ArtifactsDir = $(Build.StagingDirectory)\$(projectName)\intermediate
#>

[CmdletBinding()]
param(
    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$ArtifactsDir,

    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$IntermediateDropPath
)

# Two dictionaries are used to map the Microbuild language outputs (CHS, CHT, etc.) with both the
# folder names used to store the resource files consumed by the ADMXExtractor.exe and also
# the folder names used by the Group Policy editor in c:\Windows\GroupPolicy
# Map the Microbuild Language outputs to the OS codes to store the resource files.
$admxExtractorlanguageTable = [ordered]@{
    CHS="zh-hans";
    CHT="zh-hant";
    CSY="cs";
    DEU="de";
    ENU="en";
    ESN="es";
    FRA="fr";
    ITA="it";
    JPN="ja";
    KOR="ko";
    PLK="pl";
    PTB="pt-BR";
    RUS="ru";
    TRK="tr";
}

#  Map the Microbuild Language outputs to the admx template group policy language codes for adml files.
$admxTemplateLanguageTable = [ordered]@{
    CHS="zh-CN";
    CHT="zh-TW";
    CSY="cs-CZ";
    DEU="de-DE";
    ENU="en-US";
    ESN="es-ES";
    FRA="fr-FR";
    ITA="it-IT";
    JPN="ja-JP";
    KOR="ko-KR";
    PLK="pl-PL";
    PTB="pt-BR";
    RUS="ru-RU";
    TRK="tr-TR";
}

$admx = "admx"
$exeFilesToCopy = @( "ADMXExtractor.exe", "ADMXExtractor.exe.config" )
$templateNames = @("VisualStudio", "SSMS")
$ADMXExtractorResourcesFile = "ADMXExtractor.resources.dll"

foreach ($key in $admxExtractorlanguageTable.Keys)
{
    $value = $admxExtractorlanguageTable[$key]
    
    Write-Verbose "Key: $key, Value: $value"

    # ADMXExtractor.exe localization
    # Create each of the ADMXExtractor.exe application language folders in the IntermediateDrop folder.
    # These localized folders will be used to save ADMXExtractor.resources.dll files.
    # $(IntermediateDrop)\{admxExtractorlanguageTable.Value}
    $path = [System.IO.Path]::Combine($IntermediateDropPath, $value)
    New-Item -Path $path -ItemType Directory -Force
    Write-Verbose "Created path: $path"

    # Copy the resource files from each of the build language folders to the intermediate drop except ENU which is handled below.
    # $source: $(Build.StagingDirectory)\AdmxExtractor\localize\{admxExtractorlanguageTable.Key}\ADMXExtractor.resources.dll
    # $destination: $(IntermediateDrop)\{admxExtractorlanguageTable.Value}\ADMXExtractor.resources.dll
    if ($key -ne "ENU") 
    {    
        $source = [System.IO.Path]::Combine($ArtifactsDir, "localize", $key, $ADMXExtractorResourcesFile)
        $destination = [System.IO.Path]::Combine($path, $ADMXExtractorResourcesFile)
        Write-Verbose "Copying $ADMXExtractorResourcesFile from $source to $destination."
        Copy-Item -Path $source -Destination $destination
    }


    $value = $admxTemplateLanguageTable[$key]
    Write-Verbose "Key: $key, Value: $value"

    # ADMX Template group policy localization
    # Create each of the ADMX template language folders in Intermediate\admx for .adml files.
    # $(IntermediateDrop)\admx\{admxTemplateLanguageTable.Value}
    $path = [System.IO.Path]::Combine($IntermediateDropPath, $admx, $value)
    New-Item -Path $path -ItemType Directory -Force
    Write-Verbose "Created path: $path"

    # Copy the .adml files for all languages except ENU which is handled separately below.
    # $(Build.StagingDirectory)\AdmxExtractor\localize\{Key}\admx\VisualStudio.adml
    # To$(IntermediateDrop)\admx\{admxTemplateLanguageTable.Value}\VisualSTudio.adml
    if ($key -ne "ENU") 
    {
        foreach ($templateName in $templateNames)
        {
            $file = "$templateName.adml"
            $source = [System.IO.Path]::Combine($ArtifactsDir, "localize", $key, $admx, $file)
            if ($templateName -eq "SSMS" -and -not (Test-Path -LiteralPath $source -ErrorAction Stop))
            {
                Write-Warning "Missing $file for $value. Staging the en-US file until the translation is available."
                $source = [System.IO.Path]::Combine($ArtifactsDir, $admx, $file)
            }
            $destination = [System.IO.Path]::Combine($IntermediateDropPath, $admx, $value, $file)
            Write-Verbose "Copying $file from $source to $destination."
            Copy-Item -Path $source -Destination $destination -ErrorAction Stop
        }
    }
}

# Copy the exe and config file to the intermediate drop to be staged for consumption by the boxtool.
foreach ($file in $exeFilesToCopy)
{
    $source = [System.IO.Path]::Combine($ArtifactsDir, $file)
    $destination = [System.IO.Path]::Combine($IntermediateDropPath, $file)
    Write-Verbose "Copying $file from $source to $destination."
    Copy-Item -Path $source -Destination $destination
}

# Special handling to copy the en-US admx and adml files because they are not localized.
foreach ($templateName in $templateNames)
{
    $file = "$templateName.admx"
    $source = [System.IO.Path]::Combine($ArtifactsDir, $admx, $file)
    $destination = [System.IO.Path]::Combine($IntermediateDropPath, $admx, $file)
    Write-Verbose "Copying $file from $source to $destination."
    Copy-Item -Path $source -Destination $destination -ErrorAction Stop

    $file = "$templateName.adml"
    $source = [System.IO.Path]::Combine($ArtifactsDir, $admx, $file)
    $destination = [System.IO.Path]::Combine($IntermediateDropPath, $admx, $admxTemplateLanguageTable["ENU"], $file)
    Write-Verbose "Copying $file from $source to $destination."
    Copy-Item -Path $source -Destination $destination -ErrorAction Stop
}