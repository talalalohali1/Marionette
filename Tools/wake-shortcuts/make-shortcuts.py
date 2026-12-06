#!/usr/bin/env python3
# Copyright © 2026 Turing Software, LLC
# SPDX-License-Identifier: Apache-2.0
"""Build iPhone wake shortcuts. Configure the relay and target on import."""

import argparse
import plistlib
import shlex
import subprocess
import tempfile
import uuid
from pathlib import Path


def action(identifier, **parameters):
    return {
        "WFWorkflowActionIdentifier": "is.workflow.actions." + identifier,
        "WFWorkflowActionParameters": parameters,
    }


def question(index, key, prompt):
    return {"ActionIndex": index, "Category": "Parameter", "ParameterKey": key, "Text": prompt}


def workflow(target, script):
    text_id = str(uuid.uuid4()).upper()
    address = {
        "WFSerializationType": "WFTextTokenAttachment",
        "Value": {"Type": "ActionOutput", "OutputUUID": text_id, "OutputName": "Text"},
    }
    return {
        "WFWorkflowName": "Wake " + target,
        "WFWorkflowTypes": [],
        "WFWorkflowHasShortcutInputVariables": False,
        "WFWorkflowActions": [
            action("gettext", UUID=text_id, WFTextActionText=""),
            action("runsshscript", WFSSHHost="", WFSSHPort="22", WFSSHUser="",
                   WFSSHAuthenticationType="SSH Key", WFInput=address,
                   WFSSHScript="exec /usr/bin/perl -e " + shlex.quote(script)),
            action("openapp", WFAppIdentifier="llc.turing.Marionette",
                   WFSelectedApp={"BundleIdentifier": "llc.turing.Marionette", "Name": "Marionette"}),
        ],
        "WFWorkflowImportQuestions": [
            question(0, "WFTextActionText", f"What is the active Wi-Fi or Ethernet hardware address of the {target} you want to wake?"),
            question(1, "WFSSHHost", "What is the Tailscale name or IP of the always-on SSH relay on that local network?"),
            question(1, "WFSSHUser", "Which account do you use to sign in to the relay over SSH?"),
        ],
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="directory for the signed .shortcut files")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    script = Path(__file__).with_name("wake.pl").read_text()
    with tempfile.TemporaryDirectory() as tmp:
        for target in ("MacBook", "Mac Studio"):
            filename = f"Wake {target}.shortcut"
            source = Path(tmp) / filename
            source.write_bytes(plistlib.dumps(workflow(target, script), fmt=plistlib.FMT_BINARY))
            subprocess.run(["shortcuts", "sign", "--mode", "anyone", "--input", str(source),
                            "--output", str(args.output / filename)], check=True)


if __name__ == "__main__":
    main()
