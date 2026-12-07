//
//  Clash_DashTests.swift
//  Clash DashTests
//
//  Created by Mou Yan on 12/10/24.
//

import Testing
@testable import Clash_Dash

struct Clash_DashTests {

    @Test func proxyGroupsAreClassifiedByTheirMembers() {
        let groups = [
            ProxyGroup(name: "香港", type: "Selector", now: "HK-01", all: ["HK-01", "DIRECT"]),
            ProxyGroup(name: "流媒体", type: "Selector", now: "香港", all: ["香港", "JP-01"]),
            ProxyGroup(name: "日本", type: "URLTest", now: "JP-01", all: ["JP-01"]),
            ProxyGroup(name: "工作", type: "Selector", now: "隐藏组", all: ["隐藏组"]),
            ProxyGroup(name: "待加载", type: "Selector", now: "", all: [])
        ]
        let groupNames = Set(groups.map(\.name) + ["隐藏组"])

        let sections = ProxyGroupCategory.classify(groups, isProxyGroup: groupNames.contains)

        #expect(sections[.nodes]?.map(\.name) == ["香港", "日本"])
        #expect(sections[.rules]?.map(\.name) == ["流媒体", "工作", "待加载"])
    }

    @Test func surgeGlobalModeKeepsTheGlobalGroupVisible() {
        let server = ClashServer(name: "Surge", url: "localhost", port: "9090", secret: "", source: .surge)
        let viewModel = ProxyViewModel(server: server)
        viewModel.currentOutboundMode = "proxy"
        viewModel.groups = [
            ProxyGroup(name: "香港", type: "SurgePolicyGroup", now: "HK-01", all: ["HK-01"]),
            ProxyGroup(name: "Global Proxy", type: "SurgeGlobal", now: "香港", all: ["香港", "HK-01"])
        ]

        let sections = viewModel.getGroupsByCategory()

        #expect(sections[.nodes] == nil)
        #expect(sections[.rules]?.map(\.name) == ["Global Proxy"])
    }

}
