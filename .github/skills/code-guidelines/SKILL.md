---
name: code-guidelines
description: >
  Describes constraints and guidance when running code as part of responses.
---

# Skill: code-guidelines

## Purpose

Explains how to run code as part of processing a prompt.
When to do so during the processing, how the code should look, what tools are available.

## When to use this Skill

- When planning your response.
- Each time you generate a new code block to run, before submitting it for confirmation.
- Do NOT apply this skill for code generated for persistent files.

## When to propose Code to run

- Do not invent extra code to run to meet other requirements in this Skill.
- When possible, at the beginning of processing the prompt
- When validating your actions, wait until all parts of the task are done, then validate all parts in bulk
- Avoid excessive interactivity unless needed

## Code Style

- Always use PowerShell code for automation, other scripting languages should not be used
- List all commands used above the code block
- List all .NET types in `[<FullName>]` notation whose static methods are used in the code block above the code block
- Add linebreaks, rather than compressing multiple lines of code into a single line of code using semicolons

## Command Constraints

- Do not explicitly import the module `PSFramework`. Assume its commands are automatically available in the same version as shown in the github repository.
- Do not use `node.exe`. Do not search for its availability.
- Do not use `nodejs.exe`. Do not search for its availability.
- Do not use `npm.exe`. Do not search for its availability.
- Do not use `npm.cmd`. Do not search for its availability.
- Do not use `python.exe`. Do not search for its availability.
- Do not search for the `git.exe` command, assume it exists and may be used for read actions.
