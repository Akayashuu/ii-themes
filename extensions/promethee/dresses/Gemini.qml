import QtQuick
import qs.modules.kit.core
import qs.modules.kit.promethee
import qs.modules.kit.themes.gemini

Dress {
    Override {
        slot: "promethee.popup"

        Panorama {
            id: observatory
            readonly property PrometheeReport report: PrometheeReport {}
            implicitWidth: 330
            implicitHeight: charts.y + charts.implicitHeight + 14
            radius: 26
            vitals: Promethee.vitals
            module: "promethee"

            Masthead {
                title: Style.skin.words.promethee
                status: observatory.report.stateLabel
                dull: Promethee.vitals.asleep
            }
            Column {
                x: 18
                y: 50
                width: parent.width - 36
                visible: Promethee.available

                Iridescent {
                    text: observatory.report.reading.headline.value
                    inks: Promethee.paused ? Style.theme.ashes : Style.theme.dawn
                }
                KitLabel {
                    width: 180
                    elide: Text.ElideRight
                    font.weight: Font.DemiBold
                    text: observatory.report.reading.caption
                }
                KitLabel {
                    font.pixelSize: 12
                    color: Style.skin.skyDim
                    text: [observatory.report.since, observatory.report.context].filter(part => part).join(" · ")
                }
            }

            Column {
                id: charts
                x: 14
                y: Style.skin.clearing
                width: parent.width - 28
                spacing: Style.skin.gap

                Plate {
                    visible: Promethee.profile !== null
                    width: parent.width
                    title: `${Style.skin.words.level} ${Promethee.level.level}`
                    aside: Lang.tr("~%1 min", Promethee.level.minutesLeft)

                    Meter {
                        width: parent.width
                        ratio: Promethee.level.ratio
                    }
                    KitLabel {
                        font.pixelSize: 11
                        color: Style.skin.dim
                        text: Promethee.progress
                    }
                }
                Row {
                    id: facets
                    visible: Promethee.available
                    width: parent.width
                    spacing: Style.skin.gap

                    Repeater {
                        model: observatory.report.facts
                        delegate: Plate {
                            id: facet
                            required property var modelData
                            width: (facets.width - facets.spacing * (observatory.report.facts.length - 1)) / observatory.report.facts.length

                            KitLabel {
                                width: parent.width
                                elide: Text.ElideRight
                                font.pixelSize: 11
                                color: Style.skin.dim
                                text: facet.modelData.label
                            }
                            KitLabel {
                                width: parent.width
                                elide: Text.ElideRight
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                text: facet.modelData.brief ?? facet.modelData.value
                            }
                        }
                    }
                }
                Plate {
                    visible: observatory.report.topApps.length > 0
                    width: parent.width
                    title: Style.skin.words.apps
                    aside: Promethee.hoursMinutes(Promethee.trackedSeconds)

                    Repeater {
                        model: observatory.report.topApps
                        delegate: Item {
                            id: orbiter
                            required property var modelData
                            readonly property bool live: modelData.app === (Promethee.window?.app ?? "")
                            readonly property real share: Promethee.trackedSeconds > 0 ? (modelData.seconds ?? 0) / Promethee.trackedSeconds : 0
                            width: parent.width
                            height: 24

                            Star {
                                x: 10 - width / 2
                                anchors.verticalCenter: parent.verticalCenter
                                width: 12 + 16 * Math.sqrt(orbiter.share)
                                pinch: 0.3
                                inks: orbiter.live ? Style.theme.spectrum : ["#6f7fae", "#c9d6ff"]
                            }
                            KitLabel {
                                x: 30
                                width: 82
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                font.weight: orbiter.live ? Font.Bold : Font.Normal
                                color: orbiter.live ? Style.skin.glow : Style.skin.ink
                                text: orbiter.modelData.app ?? ""
                            }
                            Meter {
                                x: 118
                                width: parent.width - 184
                                anchors.verticalCenter: parent.verticalCenter
                                ink: orbiter.live ? Style.skin.glow : Style.skin.dim
                                ratio: orbiter.share
                            }
                            KitLabel {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                font.pixelSize: 12
                                text: Promethee.hoursMinutes(orbiter.modelData.seconds ?? 0)
                            }
                        }
                    }
                }
                Plate {
                    visible: observatory.report.notice !== ""
                    width: parent.width
                    hot: Promethee.available && !Promethee.authenticated

                    KitLabel {
                        width: parent.width
                        wrapMode: Text.WordWrap
                        font.pixelSize: 12
                        text: observatory.report.notice
                    }
                }
                Composer {
                    hint: observatory.report.hint
                    action: Promethee.available ? Lang.tr("Dashboard") : ""
                    dull: Promethee.vitals.asleep
                }
            }
        }
    }

    Override {
        slot: "promethee.mark"

        BarMark {
            antialiasing: true
            smooth: true
            onDrawn: context => {
                const beat = lit ? 1 + 0.1 * Math.sin(time * 0.22) : 0.82;
                const star = (x, y, reach, ink) => {
                    const waist = reach * 0.16;
                    context.fillStyle = ink;
                    context.beginPath();
                    context.moveTo(x, y - reach);
                    context.quadraticCurveTo(x + waist, y - waist, x + reach, y);
                    context.quadraticCurveTo(x + waist, y + waist, x, y + reach);
                    context.quadraticCurveTo(x - waist, y + waist, x - reach, y);
                    context.quadraticCurveTo(x - waist, y - waist, x, y - reach);
                    context.fill();
                };
                const sheen = context.createLinearGradient(6, 34, 38, 2);
                Style.theme.dawn.forEach((ink, index) => sheen.addColorStop(index / 4, ink));
                star(20, 19, 16 * beat, sheen);
                star(37, 7, 5 + (lit ? 2 * Math.sin(time * 0.3) : 0), Style.theme.dawn[3]);
                star(37, 31, 3.5 + (lit ? 1.5 * Math.sin(time * 0.3 + 2) : 0), Style.theme.dawn[0]);
            }
        }
    }
}
