import Foundation
@main
struct IntelChecks {
    static func main() {
        #if !arch(x86_64)
        fatalError("Expected x86_64")
        #endif
        typealias T = TemperatureSensorSelector
        precondition(T.platform(brandString: "Intel(R) Core(TM) i5-1038NG7") == .intel)
        for key in ["TC0D","TC0P","TC1C","TCXC"] {
            precondition(T.isCPUTemperatureKey(key, platform:.intel))
        }
        for key in ["Tp01","Te0a","TG0D","TC","TCBC","TC1CX","TB0T"] {
            precondition(!T.isCPUTemperatureKey(key, platform:.intel))
        }
        precondition(T.displayedCPUTemperature(readings:[("TC0D",55),("TC2C",62),("TC1C",255)], platform:.intel) == 62)
        precondition(T.displayedCPUTemperature(readings:[("TC0D",0)],platform:.intel) == nil)
        precondition(T.displayedCPUTemperature(readings:[("TC0P",80),("TC2C",62),("TC1C",59)], platform:.intel) == 62)
        let other = T.platform(brandString:"Apple A18 Pro")
        precondition(["Te05","Tp05","Tp0t","Tg0D","TB0T"].filter {
            T.isCPUTemperatureKey($0,platform:other)
        } == ["Te05","Tp05","Tp0t"])
        precondition(T.displayedCPUTemperature(readings:[("Te05",66.3),("Tp05",66.6),("Tp0t",75)], platform:other) == 75)
        let groups = CPUCoreTopology.groups(for:8)
        precondition(groups.count == 1 && groups[0].indices == Array(0..<8))
        let sampler = CPUCoreSampler()
        _ = sampler.sample(now: ProcessInfo.processInfo.systemUptime)
        Thread.sleep(forTimeInterval:0.3)
        let samples = sampler.sample(now: ProcessInfo.processInfo.systemUptime)
        print("Logical CPUs:",samples.count,"usage:",samples.compactMap{$0})
        precondition(!samples.compactMap{$0}.isEmpty)
        print("Intel checks passed")
    }
}
