// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

/// Window metadata selection does not enable screenshots, OCR or audio filtering.
struct MeetingWindowPicker: View {
    @ObservedObject private var service = MeetingService.shared
    @ObservedObject private var l10n = L10n.shared
    @Binding var selectedID: CGWindowID?
    @State private var showAll = false
    @State private var expanded = false
    private var visual: MeetingVisualStrings { FeatureStrings.meetingVisuals(l10n.language) }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if expanded || selectedID != nil {
                Picker(visual.window, selection: $selectedID) {
                    Text(visual.window).tag(Optional<CGWindowID>.none)
                    ForEach(MeetingWindowCapture.visibleWindows(service.visualWindows,
                        showAll: showAll, selectedID: selectedID)) { window in
                        Text(window.label).tag(Optional(window.id))
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
                .accessibilityLabel(visual.window)
                Toggle(visual.showAllWindows, isOn: $showAll)
                Text(visual.windowFilterHint).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if !showAll && !service.refreshingVisualWindows
                    && !service.visualWindows.contains(where: \.isMeetingCandidate) {
                    Text(visual.noMeetingWindows).foregroundStyle(.secondary)
                }
            }
            if let error = service.errorMessage, expanded {
                Text(error).foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(expanded ? visual.refresh : visual.window) {
                expanded = true
                Task { await service.refreshVisualWindows() }
            }
            .disabled(service.refreshingVisualWindows)
        }
        .font(.caption)
        .onChange(of: service.visualWindows) { _, windows in
            if let selectedID, !windows.contains(where: { $0.id == selectedID }) {
                self.selectedID = nil
            }
        }
    }
}
