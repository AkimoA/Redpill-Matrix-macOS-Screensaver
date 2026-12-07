//
// This file is part of Red Pill
// A 3D Metal "Matrix" screensaver for Mac OS X
// Copyright (C) 2002, 2003 mathew <meta@pobox.com>
// Copyright (C) 2016 px3 <rr@rdsroot.net>
// Copyright (C) 2025 AkimoA
//
// Red Pill is free software; you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation; either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program; if not, write to the Free Software
// Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
// or visit <URL:http://www.fsf.org/>

import Cocoa
import ScreenSaver

// Strings to use when saving the preferences
let stripsKey = "strips"
let velocityKey = "velocity"
let depthKey = "depth"
let cyclingKey = "cycling"
let fallingKey = "falling"
let cursorKey = "cursor"
let hueKey = "hue"
let topstartKey = "topstart"
let mainonlyKey = "mainonly"
let fogEnabledKey = "fogEnabled"

// Default values for same
let stripsDefault = "50"
let velocityDefault = "40"
let depthDefault = "200"
let cyclingDefault = "5"
let fallingDefault = "2"
let cursorDefault = "10"
let hueDefault = "120"
let topstartDefault = "YES"
let topstartDefaultBoolean = true
let mainonlyDefault = "NO"
let mainonlyDefaultBoolean = false
let fogEnabledDefaultBoolean = true

// Notification to send the main object
let prefsNotification = "PreferencesChanged"

@objc(MatrixPrefsWindow)
public class MatrixPrefsWindow: NSWindowController {
    
    // IBOutlets for our controls from the nib file (matching original Objective-C names)
    @IBOutlet private var strips: NSSlider!
    @IBOutlet private var velocity: NSSlider!
    @IBOutlet private var depth: NSSlider!
    @IBOutlet private var cycling: NSSlider!
    @IBOutlet private var falling: NSSlider!
    @IBOutlet private var cursor: NSSlider!
    // The nib still calls these "fog" and "spoon": the fog slider is now the hue slider,
    // and the spoon checkbox is now the fog on/off checkbox. They are relabelled in windowDidLoad.
    @IBOutlet private var fog: NSSlider!
    @IBOutlet private var topstart: NSButton!
    @IBOutlet private var mainonly: NSButton!
    @IBOutlet private var spoon: NSButton!
    @IBOutlet private var version: NSTextField?
    
    // Return the name of the nib file to load
    public override var windowNibName: String? {
        return "Matrix"
    }
    
    // Override to load defaults and version when window is loaded
    public override func windowDidLoad() {
        super.windowDidLoad()
        
        // Display version if version label exists
        displayVersion()
        
        // Turn the old fog slider and spoon checkbox into the hue slider and fog checkbox
        setUpHueAndFogControls()
        
        // Load the default values into the controls
        loadDefaults(nil)
    }
    
    // The nib can't be edited here, so relabel the controls at runtime.
    // The labels are found by position relative to the slider, so this works in every localization.
    private func setUpHueAndFogControls() {
        if let slider = fog {
            slider.minValue = 0.0
            slider.maxValue = 360.0
            slider.toolTip = "Which color should the code be? 120 is classic green."
            
            let sliderFrame = slider.frame
            var title: NSTextField?
            var ends: [NSTextField] = []
            
            for case let label as NSTextField in (slider.superview?.subviews ?? []) {
                let f = label.frame
                let overlapsHorizontally = (f.maxX > sliderFrame.minX) && (f.minX < sliderFrame.maxX)
                if !overlapsHorizontally {
                    continue
                }
                // The title is just above the slider, the end labels just below it
                let distanceAbove = f.midY - sliderFrame.maxY
                let distanceBelow = sliderFrame.minY - f.midY
                if distanceAbove > 0 && distanceAbove < 20 {
                    if title == nil || f.midY < (title?.frame.midY ?? 0) {
                        title = label
                    }
                } else if distanceBelow > 0 && distanceBelow < 20 {
                    ends.append(label)
                }
            }
            
            title?.stringValue = "Color"
            ends.sort { $0.frame.minX < $1.frame.minX }
            if ends.count >= 2 {
                ends.first?.stringValue = "0"
                ends.last?.stringValue = "360"
            }
        }
        
        spoon?.title = "Enable fog"
    }
    
    // Method to display the version
    private func displayVersion() {
        if let versionField = version {
            if let version = Bundle(for: type(of: self)).object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String {
                versionField.stringValue = "Version \(version)"
            } else {
                versionField.stringValue = "Version Unknown"
            }
        }
    }
    

    
    @objc func loadDefaults(_ notification: Notification?) {
        // Work out what our defaults are called
        guard let identifier = Bundle(for: type(of: self)).bundleIdentifier else {
            logError("window", note: "Trying to load preferences but identifier is nil.")
            return
        }
        
        // Load defaults
        if let defaults = ScreenSaverDefaults(forModuleWithName: identifier) {
            // Scale the values appropriately and set the saver parameters
            strips?.floatValue = defaults.float(forKey: stripsKey)
            velocity?.floatValue = defaults.float(forKey: velocityKey)
            depth?.floatValue = defaults.float(forKey: depthKey)
            cycling?.floatValue = defaults.float(forKey: cyclingKey)
            falling?.floatValue = defaults.float(forKey: fallingKey)
            cursor?.floatValue = defaults.float(forKey: cursorKey)
            fog?.floatValue = defaults.float(forKey: hueKey)
            topstart?.state = defaults.bool(forKey: topstartKey) ? .on : .off
            mainonly?.state = defaults.bool(forKey: mainonlyKey) ? .on : .off
            spoon?.state = defaults.bool(forKey: fogEnabledKey) ? .on : .off
        }
    }
    
    // Reset the values of the sliders to their defaults
    @IBAction func reset(_ sender: Any) {
        strips?.floatValue = Float(stripsDefault) ?? 50.0
        velocity?.floatValue = Float(velocityDefault) ?? 40.0
        depth?.floatValue = Float(depthDefault) ?? 200.0
        cycling?.floatValue = Float(cyclingDefault) ?? 5.0
        falling?.floatValue = Float(fallingDefault) ?? 2.0
        cursor?.floatValue = Float(cursorDefault) ?? 10.0
        fog?.floatValue = Float(hueDefault) ?? 120.0
        topstart?.state = topstartDefaultBoolean ? .on : .off
        mainonly?.state = mainonlyDefaultBoolean ? .on : .off
        spoon?.state = fogEnabledDefaultBoolean ? .on : .off
    }
    
    // The About button takes them to a web site
    @IBAction func about(_ sender: Any) {
        if let url = URL(string: "https://github.com/AkimoA/Redpill-2027") {
            NSWorkspace.shared.open(url)
        }
    }
    
    // End the sheet, even if the system didn't tell us who the parent window is
    private func closeSheet() {
        guard let window = window else {
            return
        }
        debugTrace("closeSheet, has sheetParent: \(window.sheetParent != nil)")
        if let parent = window.sheetParent {
            parent.endSheet(window)
        } else {
            NSApp.endSheet(window)
            window.orderOut(nil)
        }
    }
    
    @IBAction func cancel(_ sender: Any) {
        closeSheet()
    }
    
    @IBAction func spoonclick(_ sender: Any) {
        // The nib still sends the (former) spoon checkbox click here; nothing to do
    }
    

    
    @IBAction func ok(_ sender: Any) {
        guard let identifier = Bundle(for: type(of: self)).bundleIdentifier else {
            logError("ok", note: "Trying to save preferences but identifier is nil.")
            closeSheet()
            return
        }
        
        if let defaults = ScreenSaverDefaults(forModuleWithName: identifier) {
            // Set values based on new positions and states of UI elements
            defaults.set(strips?.floatValue ?? Float(stripsDefault) ?? 50.0, forKey: stripsKey)
            defaults.set(velocity?.floatValue ?? Float(velocityDefault) ?? 40.0, forKey: velocityKey)
            defaults.set(depth?.floatValue ?? Float(depthDefault) ?? 200.0, forKey: depthKey)
            defaults.set(cycling?.floatValue ?? Float(cyclingDefault) ?? 5.0, forKey: cyclingKey)
            defaults.set(falling?.floatValue ?? Float(fallingDefault) ?? 2.0, forKey: fallingKey)
            defaults.set(cursor?.floatValue ?? Float(cursorDefault) ?? 10.0, forKey: cursorKey)
            defaults.set(fog?.floatValue ?? Float(hueDefault) ?? 120.0, forKey: hueKey)
            defaults.set(topstart?.state == .on, forKey: topstartKey)
            defaults.set(mainonly?.state == .on, forKey: mainonlyKey)
            defaults.set(spoon?.state == .on, forKey: fogEnabledKey)
            
            // Update to disk
            defaults.synchronize()
        }
        
        // Tell the main screensaver loop to reload the preferences from us
        NotificationCenter.default.post(name: Notification.Name(prefsNotification), object: nil)
        
        closeSheet()
    }
}
