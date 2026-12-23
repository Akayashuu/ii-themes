import Quickshell
import qs.modules.kit.bar
import qs.modules.kit.core

Scope {
    LazyLoader {
        active: Style.dressed
        component: BarFrames {}
    }
    LazyLoader {
        active: !Style.dressed
        component: UpstreamVerticalBar {}
    }
}
