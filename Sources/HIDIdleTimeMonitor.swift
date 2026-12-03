import Foundation
import IOKit

// IOHIDSystem records activity that does not become a regular CGEvent. This
// includes taps on a Touch Bar whose display has been powered off.
final class HIDIdleTimeMonitor
{
    private let service: io_service_t

    init()
    {
        guard let matching = IOServiceMatching("IOHIDSystem") else
        {
            fatalError("Could not create an IOHIDSystem match")
        }

        service = IOServiceGetMatchingService(kIOMainPortDefault, matching)

        guard service != IO_OBJECT_NULL else
        {
            fatalError("IOHIDSystem is unavailable")
        }
    }

    deinit
    {
        IOObjectRelease(service)
    }

    var idleSeconds: TimeInterval
    {
        guard let property = IORegistryEntryCreateCFProperty(
            service,
            "HIDIdleTime" as CFString,
            kCFAllocatorDefault,
            0
        )?.takeRetainedValue(),
        let nanoseconds = property as? NSNumber else
        {
            return .infinity
        }

        return nanoseconds.doubleValue / 1_000_000_000.0
    }
}
