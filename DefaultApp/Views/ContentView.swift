import SwiftUI

struct ContentView: View {
    @State private var catalog = FileTypeCatalog()
    @State private var selection: FileTypeItem?
    @State private var searchText = ""
    @State private var selectedTab: FileTypeListTab = .common
    @State private var isAddingExtension = false
    @State private var isShowingInfo = false
    @State private var columnVisibility: NavigationSplitViewVisibility = .all

    private var isSidebarVisible: Bool {
        columnVisibility != .detailOnly
    }

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            FileTypeListView(
                catalog: catalog,
                selection: $selection,
                searchText: $searchText,
                selectedTab: $selectedTab,
                onRefresh: {
                    Task { await catalog.refreshInstalledExtensions() }
                },
                onAdd: { isAddingExtension = true }
            )
            .navigationSplitViewColumnWidth(340) // Lock the width of the sidebar (fixed/non-resizable)
            .toolbar(removing: .sidebarToggle) // Clean title bar above sidebar
        } detail: {
            Group {
                if let selection {
                    AppPickerView(fileType: selection) {
                        catalog.refreshDefaultAppName(for: selection)
                    }
                } else {
                    ContentUnavailableView(
                        "选择文件类型",
                        systemImage: "doc.badge.gearshape",
                        description: Text("从左侧列表选择一个扩展名，查看并修改其默认打开方式。")
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .searchable(text: $searchText, placement: .toolbar, prompt: "搜索扩展名")
            .toolbar(removing: .sidebarToggle)
            .toolbar {
                // When sidebar is hidden, show toggle button in detail toolbar to reopen it
                if !isSidebarVisible {
                    ToolbarItem(placement: .navigation) {
                        Button {
                            SidebarToggle.perform()
                        } label: {
                            Label("展开侧边栏", systemImage: "sidebar.left")
                        }
                    }
                }
            }
        }
        .navigationSplitViewStyle(.balanced)
        .toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
        .sheet(isPresented: $isAddingExtension) {
            AddExtensionSheet { raw in
                let item = try catalog.addCustomExtension(raw)
                selectedTab = .supplement
                selection = item
                return item
            }
            .presentationBackground(.regularMaterial)
        }
        .sheet(isPresented: $isShowingInfo) {
            InfoView(isPresented: $isShowingInfo)
                .presentationBackground(.regularMaterial)
        }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("ShowInfo"))) { _ in
            isShowingInfo = true
        }
        .task {
            await catalog.loadIfNeeded()
            if selection == nil {
                selection = catalog.commonItems.first
            }
        }
    }
}

#Preview {
    ContentView()
}

private struct InfoView: View {
    @Binding var isPresented: Bool

    var body: some View {
        VStack(spacing: 16) {
            // High-resolution App Icon dynamically loaded from current application bundle
            Image(nsImage: NSApplication.shared.applicationIconImage)
                .resizable()
                .frame(width: 64, height: 64)
                .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 4)

            VStack(spacing: 4) {
                Text("DefaultApp")
                    .font(.title3.weight(.bold))
                
                Text("Version 1.0 (Build 2026)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 8) {
                Text("一款高品质、原生且高效的 macOS 文件关联管理工具。支持一键智能扫描并查看或修改任意扩展名的系统默认打开方式。")
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                
                Text("作者：Samuel Luo")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)

            Button("确定") {
                isPresented = false
            }
            .buttonStyle(.glassProminent)
            .keyboardShortcut(.defaultAction)
            .pointingHandCursor()
            .padding(.top, 8)
        }
        .padding(.vertical, 24)
        .padding(.horizontal, 24)
        .frame(width: 360)
    }
}
