{
    "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#",
    "contentVersion": "1.0.0.0",
    "parameters": {
        "imageTemplates_avd_aib_win11_26h2_name": {
            "defaultValue": "avd-aib-win11-26h2",
            "type": "String"
        },
        "galleries_si_avd_corp_image_gallery_externalid": {
            "defaultValue": "/subscriptions/dc78384a-5126-4634-8758-550dac927da4/resourceGroups/avd-images/providers/microsoft.compute/galleries/si_avd_corp_image_gallery",
            "type": "String"
        },
        "virtualNetworks_vnet_lz_corp_avd_img_externalid": {
            "defaultValue": "/subscriptions/dc78384a-5126-4634-8758-550dac927da4/resourceGroups/avd-corp-network/providers/Microsoft.Network/virtualNetworks/vnet-lz-corp-avd-img",
            "type": "String"
        }
    },
    "variables": {},
    "resources": [
        {
            "type": "Microsoft.VirtualMachineImages/imageTemplates",
            "apiVersion": "2025-10-01",
            "name": "[parameters('imageTemplates_avd_aib_win11_26h2_name')]",
            "location": "southcentralus",
            "tags": {
                "AVD_IMAGE_TEMPLATE": "AVD_IMAGE_TEMPLATE",
                "Application": "Virtual Desktop",
                "CoreInfraType": "Compute Infrastructure",
                "CreatedBy": "sa-mieize@shermco.com",
                "DateCreated": "12/20/2026",
                "Environment": "Prod",
                "OperatingSystem": "Windows 11",
                "ServiceName": "Azure Virtual Desktop"
            },
            "identity": {
                "type": "UserAssigned",
                "userAssignedIdentities": {
                    "/subscriptions/dc78384a-5126-4634-8758-550dac927da4/resourcegroups/avd-imagebuilder/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-avd-aib-prod": {}
                }
            },
            "properties": {
                "buildTimeoutInMinutes": 120,
                "customize": [
                    {
                        "destination": "C:\\AVDImage\\installLanguagePacks.ps1",
                        "name": "avdBuiltInScript_installLanguagePacks",
                        "sha256Checksum": "a64eeea6d59b53c172e434e05af5ccad39aa842062ae78ec13134cfa63b361ba",
                        "sourceUri": "https://raw.githubusercontent.com/Azure/RDS-Templates/master/CustomImageTemplateScripts/CustomImageTemplateScripts_2024-03-27/InstallLanguagePacks.ps1",
                        "type": "File"
                    },
                    {
                        "inline": [
                            "C:\\AVDImage\\installLanguagePacks.ps1 -LanguageList \"English (United States)\""
                        ],
                        "name": "avdBuiltInScript_installLanguagePacks-parameter",
                        "runAsSystem": true,
                        "runElevated": true,
                        "type": "PowerShell"
                    },
                    {
                        "name": "avdBuiltInScript_installLanguagePacks-windowsUpdate",
                        "searchCriteria": "",
                        "type": "WindowsUpdate",
                        "updateLimit": 0
                    },
                    {
                        "name": "avdBuiltInScript_installLanguagePacks-windowsRestart",
                        "restartCheckCommand": "",
                        "restartCommand": "",
                        "restartTimeout": "10m",
                        "type": "WindowsRestart"
                    },
                    {
                        "name": "avdBuiltInScript_disableStorageSense",
                        "runAsSystem": true,
                        "runElevated": true,
                        "scriptUri": "https://raw.githubusercontent.com/Azure/RDS-Templates/master/CustomImageTemplateScripts/CustomImageTemplateScripts_2024-03-27/DisableStorageSense.ps1",
                        "sha256Checksum": "558180fc9d73ed3d7ccc922e38eff3f28e10eaeddca89e32b66e2ded7390ff5a",
                        "type": "PowerShell"
                    },
                    {
                        "destination": "C:\\AVDImage\\setDefaultLanguage.ps1",
                        "name": "avdBuiltInScript_setDefaultLanguage",
                        "sha256Checksum": "c635a72f8466be41d757ef1d0cd497238094ec5b05d9cb12713397afd5bb9672",
                        "sourceUri": "https://raw.githubusercontent.com/Azure/RDS-Templates/master/CustomImageTemplateScripts/CustomImageTemplateScripts_2024-03-27/SetDefaultLang.ps1",
                        "type": "File"
                    },
                    {
                        "inline": [
                            "C:\\AVDImage\\setDefaultLanguage.ps1 -Language \"English (United States)\""
                        ],
                        "name": "avdBuiltInScript_setDefaultLanguage-parameter",
                        "runAsSystem": true,
                        "runElevated": true,
                        "type": "PowerShell"
                    },
                    {
                        "name": "avdBuiltInScript_setDefaultLanguage-windowsUpdate",
                        "searchCriteria": "",
                        "type": "WindowsUpdate",
                        "updateLimit": 0
                    },
                    {
                        "name": "avdBuiltInScript_setDefaultLanguage-windowsRestart",
                        "restartCheckCommand": "",
                        "restartCommand": "",
                        "restartTimeout": "5m",
                        "type": "WindowsRestart"
                    },
                    {
                        "name": "avdBuiltInScript_timeZoneRedirection",
                        "runAsSystem": true,
                        "runElevated": true,
                        "scriptUri": "https://raw.githubusercontent.com/Azure/RDS-Templates/master/CustomImageTemplateScripts/CustomImageTemplateScripts_2024-03-27/TimezoneRedirection.ps1",
                        "sha256Checksum": "b8dbc50b02f64cc7a99f6eeb7ada676673c9e431255e69f3e7a97a027becd8d5",
                        "type": "PowerShell"
                    },
                    {
                        "destination": "C:\\AVDImage\\enableFslogix.ps1",
                        "name": "avdBuiltInScript_enableFsLogix",
                        "sha256Checksum": "027ecbc0bccd42c6e7f8fc35027c55691fba7645d141c9f89da760fea667ea51",
                        "sourceUri": "https://raw.githubusercontent.com/Azure/RDS-Templates/master/CustomImageTemplateScripts/CustomImageTemplateScripts_2024-03-27/FSLogix.ps1",
                        "type": "File"
                    },
                    {
                        "inline": [
                            "C:\\AVDImage\\enableFslogix.ps1 -FSLogixInstaller \"https://aka.ms/fslogix_download\" -VHDSize \"30000\" -ProfilePath \"\\\\siavdprofiles.file.shermco.ind\\fslogix\""
                        ],
                        "name": "avdBuiltInScript_enableFsLogix-parameter",
                        "runAsSystem": true,
                        "runElevated": true,
                        "type": "PowerShell"
                    },
                    {
                        "name": "avdBuiltInScript_windowsUpdate",
                        "searchCriteria": "",
                        "type": "WindowsUpdate",
                        "updateLimit": 0
                    },
                    {
                        "name": "avdBuiltInScript_windowsUpdate-windowsRestart",
                        "restartCheckCommand": "",
                        "restartCommand": "",
                        "restartTimeout": "",
                        "type": "WindowsRestart"
                    },
                    {
                        "name": "avdBuiltInScript_adminSysPrep",
                        "runAsSystem": true,
                        "runElevated": true,
                        "scriptUri": "https://raw.githubusercontent.com/Azure/RDS-Templates/master/CustomImageTemplateScripts/CustomImageTemplateScripts_2024-03-27/AdminSysPrep.ps1",
                        "sha256Checksum": "1dcaba4823f9963c9e51c5ce0adce5f546f65ef6034c364ef7325a0451bd9de9",
                        "type": "PowerShell"
                    }
                ],
                "distribute": [
                    {
                        "artifactTags": {
                            "AVD_CIT_IMAGE_TEMPLATE": "AVD_CIT_IMAGE_TEMPLATE"
                        },
                        "excludeFromLatest": true,
                        "galleryImageId": "[concat(parameters('galleries_si_avd_corp_image_gallery_externalid'), '/images/avd-win11-multisession')]",
                        "replicationRegions": [
                            "southcentralus"
                        ],
                        "runOutputName": "output",
                        "type": "SharedImage"
                    }
                ],
                "source": {
                    "exactVersion": "26300.10251.261209",
                    "offer": "windows-11",
                    "publisher": "microsoftwindowsdesktop",
                    "sku": "win11-26h2-avd",
                    "type": "PlatformImage",
                    "version": "latest"
                },
                "stagingResourceGroup": "/subscriptions/dc78384a-5126-4634-8758-550dac927da4/resourceGroups/avd-imagebuilder-staging",
                "vmProfile": {
                    "osDiskSizeGB": 127,
                    "vmSize": "Standard_D2as_v6",
                    "vnetConfig": {
                        "subnetId": "[concat(parameters('virtualNetworks_vnet_lz_corp_avd_img_externalid'), '/subnets/snet-avd-aib-build')]",
                        "proxyVmSize": "Standard_B2as_V2"
                    }
                }
            }
        }
    ]
}