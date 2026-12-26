#Requires -Version 5.1
#Requires -Modules ActiveDirectory
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Idempotently provisions standard Active Directory lab accounts for the Corp IT Help Desk lab.

.DESCRIPTION
    Creates the lab's Active Directory user accounts across their designated least-privilege
    Organizational Units (OUs), applies forced password change at first logon for active users,
    keeps terminated/hold accounts disabled inside OU=Disabled-Accounts, and verifies group
    membership without hardcoding or logging any plaintext passwords.

    Supports -WhatIf for safe dry-run validation and emits a structured summary table of all
    Created / Existing / Skipped / Failed results.

.PARAMETER DomainDN
    Target Active Directory domain distinguished name. Defaults to 'DC=corp,DC=local'.

.PARAMETER UserPrincipalSuffix
    UPN suffix assigned to created accounts. Defaults to 'corp.local'.

.PARAMETER LogPath
    Optional file path for a PowerShell transcript audit log. Defaults to no file written unless specified.

.EXAMPLE
    .\create-test-users.ps1 -WhatIf
    Previews all AD accounts and group assignments without making changes.

.EXAMPLE
    .\create-test-users.ps1 -LogPath "C:\Logs\ad-lab-provisioning.log"
    Prompts securely for a temporary password, provisions missing accounts, and writes an audit log.

.NOTES
    Author       : Promise O. Imafidon (Corp IT Help Desk Lab)
    Version      : 1.0
    Last Tested  : 2026-12-27
    Environment  : Windows Server 2025 DC (DC01 / corp.local / 192.168.10.10)
    Security     : Zero plaintext passwords stored; runtime SecureString prompt only.
#>

[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param (
    [Parameter(Mandatory = $false)]
    [string]$DomainDN = 'DC=corp,DC=local',

    [Parameter(Mandatory = $false)]
    [string]$UserPrincipalSuffix = 'corp.local',

    [Parameter(Mandatory = $false)]
    [string]$LogPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ($LogPath) {
    $logDir = Split-Path -Path $LogPath -Parent
    if ($logDir -and -not (Test-Path -Path $logDir)) {
        New-Item -Path $logDir -ItemType Directory -Force | Out-Null
    }
    Start-Transcript -Path $LogPath -Append | Out-Null
}

try {
    # Prompt once at runtime; SecureString keeps plaintext credentials out of source control and logs.
    $tempPassword = $null
    if (-not $WhatIfPreference) {
        $tempPassword = Read-Host -Prompt 'Enter temporary initial password for newly created accounts (meets 12-char policy)' -AsSecureString
    }

    # Define lab account inventory matching the verified Corp IT Help Desk lab baseline.
    $accounts = @(
        @{
            Name                  = 'Tier1 Agent'
            GivenName             = 'Tier1'
            Surname               = 'Agent'
            SamAccountName        = 't1.agent'
            OU                    = "OU=IT-Staff,$DomainDN"
            Enabled               = $true
            ChangePasswordAtLogon = $true
            Group                 = 'HelpDesk-Tier1'
            Description           = 'Tier-1 Help Desk agent (least privilege; delegated on OU=Departments)'
        },
        @{
            Name                  = 'John Smith'
            GivenName             = 'John'
            Surname               = 'Smith'
            SamAccountName        = 'j.smith'
            OU                    = "OU=Departments,$DomainDN"
            Enabled               = $true
            ChangePasswordAtLogon = $true
            Group                 = 'GG-HR'
            Description           = 'Standard end user (HR department)'
        },
        @{
            Name                  = 'Mary Jones'
            GivenName             = 'Mary'
            Surname               = 'Jones'
            SamAccountName        = 'm.jones'
            OU                    = "OU=Departments,$DomainDN"
            Enabled               = $true
            ChangePasswordAtLogon = $true
            Group                 = 'GG-Sales'
            Description           = 'Standard end user (Sales department)'
        },
        @{
            Name                  = 'Sarah Jenkins'
            GivenName             = 'Sarah'
            Surname               = 'Jenkins'
            SamAccountName        = 's.jenkins'
            OU                    = "OU=Departments,$DomainDN"
            Enabled               = $true
            ChangePasswordAtLogon = $true
            Group                 = 'GG-HR'
            Description           = 'New hire onboarded under TKT-014 (#797099)'
        },
        @{
            Name                  = 'Old User'
            GivenName             = 'Old'
            Surname               = 'User'
            SamAccountName        = 'old.user'
            OU                    = "OU=Disabled-Accounts,$DomainDN"
            Enabled               = $false
            ChangePasswordAtLogon = $false
            Group                 = $null
            Description           = 'Disabled legacy account (security hold baseline)'
        },
        @{
            Name                  = 'Alex Carter'
            GivenName             = 'Alex'
            Surname               = 'Carter'
            SamAccountName        = 'a.carter'
            OU                    = "OU=Disabled-Accounts,$DomainDN"
            Enabled               = $false
            ChangePasswordAtLogon = $false
            Group                 = $null
            Description           = 'Disabled account security hold (TKT-003 / #402737)'
        }
    )

    $results = [System.Collections.Generic.List[PSCustomObject]]::new()

    foreach ($acct in $accounts) {
        $sam = $acct.SamAccountName
        $userStatus = 'Unknown'
        $groupStatus = 'N/A'

        try {
            $existingUser = Get-ADUser -Filter "SamAccountName -eq '$sam'" -ErrorAction SilentlyContinue

            if ($existingUser) {
                $userStatus = 'Existing (Skipped)'
            }
            elseif ($PSCmdlet.ShouldProcess("$sam in $($acct.OU)", 'Create AD user account')) {
                $newUserParams = @{
                    Name                  = $acct.Name
                    GivenName             = $acct.GivenName
                    Surname               = $acct.Surname
                    SamAccountName        = $sam
                    UserPrincipalName     = "$sam@$UserPrincipalSuffix"
                    Path                  = $acct.OU
                    AccountPassword       = $tempPassword
                    Enabled               = $acct.Enabled
                    ChangePasswordAtLogon = $acct.ChangePasswordAtLogon
                    Description           = $acct.Description
                }
                New-ADUser @newUserParams
                $userStatus = 'Created'
            }
            else {
                $userStatus = 'WhatIf (Preview)'
            }

            if ($acct.Group) {
                $adGroup = Get-ADGroup -Filter "Name -eq '$($acct.Group)'" -ErrorAction SilentlyContinue
                if (-not $adGroup) {
                    $groupStatus = "Group Missing ($($acct.Group))"
                }
                else {
                    $isMember = $false
                    if ($existingUser) {
                        $members = Get-ADGroupMember -Identity $adGroup -ErrorAction SilentlyContinue |
                            Select-Object -ExpandProperty SamAccountName
                        $isMember = ($members -contains $sam)
                    }

                    if ($isMember) {
                        $groupStatus = "Already in $($acct.Group)"
                    }
                    elseif ($PSCmdlet.ShouldProcess("$sam -> $($acct.Group)", 'Add AD group membership')) {
                        Add-ADGroupMember -Identity $adGroup -Members $sam
                        $groupStatus = "Added to $($acct.Group)"
                    }
                    else {
                        $groupStatus = "WhatIf -> $($acct.Group)"
                    }
                }
            }
        }
        catch {
            $userStatus = "Failed: $($_.Exception.Message)"
            Write-Warning "Error processing '$sam': $($_.Exception.Message)"
        }

        $results.Add([PSCustomObject]@{
            SamAccountName = $sam
            OU             = $acct.OU
            Enabled        = $acct.Enabled
            AccountAction  = $userStatus
            GroupAction    = $groupStatus
        })
    }

    Write-Output ''
    Write-Output '=== AD Lab Provisioning Summary ==='
    $results | Format-Table -AutoSize
}
finally {
    if ($LogPath) {
        Stop-Transcript | Out-Null
    }
}
