import QtQuick

Grid {
    id: root
    required property WingPlan plan

    x: plan.railed ? (plan.leftward ? 0 : plan.width - plan.rail) + (plan.rail - width) / 2 : plan.width - width - 14
    y: 14
    columns: plan.railed ? 1 : children.length
    spacing: 6
}
