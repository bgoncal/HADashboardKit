#if os(tvOS)
/// One thing the remote can do to an entity from its details.
struct TVEntityControl: Identifiable, Equatable {
    /// An action on the entity: what it is called and what it sends.
    struct Call: Equatable {
        let domain: Domain
        let service: Service
        var data: [String: HADashboardValue] = [:]
    }

    /// One of the values a choice is made from.
    struct Option: Equatable {
        let label: String
        let call: Call
        /// Whether it is the one chosen now.
        let isOn: Bool
    }

    enum Kind: Equatable {
        /// A button. `isOn` marks the one of several that is chosen now.
        case button(icon: MaterialDesignIcons, call: Call, isOn: Bool)
        /// A value moved a step at a time. A missing call is a value at its end.
        case stepper(value: String, decrease: Call?, increase: Call?)
        /// One of several values, picked from a menu: there may be dozens of them.
        case choice(icon: MaterialDesignIcons, options: [Option])

        static func == (lhs: Kind, rhs: Kind) -> Bool {
            switch (lhs, rhs) {
            case let (.button(leftIcon, leftCall, leftOn), .button(rightIcon, rightCall, rightOn)):
                leftIcon.name == rightIcon.name && leftCall == rightCall && leftOn == rightOn
            case let (.stepper(leftValue, leftDown, leftUp), .stepper(rightValue, rightDown, rightUp)):
                leftValue == rightValue && leftDown == rightDown && leftUp == rightUp
            case let (.choice(leftIcon, leftOptions), .choice(rightIcon, rightOptions)):
                leftIcon.name == rightIcon.name && leftOptions == rightOptions
            default:
                false
            }
        }
    }

    let id: String
    let label: String
    let kind: Kind
}
#endif
