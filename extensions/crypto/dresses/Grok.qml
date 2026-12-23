import QtQuick
import qs.modules.kit.core
import qs.modules.kit.crypto

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const ring = front => {
                    for (let step = 0; step < 80; step++) {
                        const angle = step / 80 * Math.PI * 2;
                        const gleam = wrap(angle - time * 0.12, Math.PI * 2) < 0.8;
                        if (Math.sin(angle) >= 0 === front)
                            paintPixels(context, centre + Math.round(10.4 * Math.cos(angle)), middle + 1 + Math.round(4.6 * Math.sin(angle) - Math.cos(angle) * 2), 1, gleam ? "#ffffff" : front ? "#5c5c5c" : over("#ffffff", 0.55));
                    }
                };
                ring(false);
                disc(context, 7, (distance, angle, x, y) => x + y > 6 + dither(x + 8, y + 8) * 3 ? "#8b8b8b" : distance > 6.4 ? "#c4c4c4" : "#ffffff", centre, middle - 1);
                ring(true);
                engrave(context, "#000000", centre, middle - 1);
                for (const [x, y, phase] of [[2, 2, 0], [20, 16, 9], [3, 16, 17]])
                    paintPixels(context, x, y, 1, over("#ffffff", (time + phase) % 26 < 4 ? 1 : 0.35));
            }
        }
    }
    Override {
        slot: "crypto.popup"

        Panorama {
            id: system
            readonly property var skin: Style.skin
            readonly property var headline: Crypto.splitPrice(Crypto.price)
            readonly property color beam: Style.skin.glow
            readonly property var ranking: Crypto.coins.map(coin => Crypto.numeric(coin.change_24h)).sort((left, right) => left - right)
            property real phase: 0
            implicitWidth: 420
            implicitHeight: plates.y + plates.implicitHeight + 12
            vitals: Crypto.vitals
            module: "crypto"
            backdrop.visible: false

            function reachOf(coin) {
                const rank = ranking.indexOf(Crypto.numeric(coin.change_24h));
                return 92 + 92 * (ranking.length > 1 ? rank / (ranking.length - 1) : 0.5);
            }

            FrameAnimation {
                running: system.visible && Style.animated
                onTriggered: system.phase = (system.phase + frameTime * (0.3 + system.vitals.agitation * 1.4)) % 50000
            }

            BlackHole {
                anchors.fill: parent
                grain: 3
                girth: 30
                lean: -sky.lean
                centre: Qt.vector2d(sky.width / 2, sky.middle)
                phase: system.phase
                heat: system.vitals.level
                ember: system.vitals.stormy ? 1 : 0
                pallor: Style.theme.pallor ?? 0
            }

            Item {
                id: sky
                readonly property real lean: 0.16
                readonly property real flatness: 0.36
                readonly property real middle: height / 2 + 12
                width: parent.width
                height: 226

                PixelScene {
                    id: chart
                    anchors.fill: parent
                    still: true
                    vitals: system.vitals
                    cue: `${Crypto.symbol}/${system.ranking.join()}`
                    onDrawn: context => {
                        for (const coin of Crypto.coins) {
                            const reach = system.reachOf(coin);
                            const steps = Math.round(reach / 2.2);
                            for (let step = 0; step < steps; step++) {
                                const spot = sky.spotAt(reach, step / steps * Math.PI * 2);
                                paintPixels(context, Math.round(spot.x / pixelSize), Math.round(spot.y / pixelSize), 1, Qt.alpha(system.beam, coin.active ? 0.8 : 0.35));
                            }
                        }
                    }
                }

                function spotAt(reach, angle) {
                    const along = reach * Math.cos(angle);
                    const across = reach * flatness * Math.sin(angle);
                    return Qt.point(width / 2 + along * Math.cos(lean) + across * Math.sin(lean), middle - along * Math.sin(lean) + across * Math.cos(lean));
                }

                Repeater {
                    model: Crypto.coins
                    delegate: Item {
                        id: planet
                        required property var modelData
                        required property int index
                        readonly property real reach: system.reachOf(modelData)
                        readonly property real angle: index * 2.4 + 0.5 + system.phase * 14 / reach
                        readonly property point spot: sky.spotAt(reach, angle)
                        readonly property bool behind: Math.sin(angle) < 0
                        x: Math.round(spot.x - width / 2)
                        y: Math.round(spot.y - height / 2)
                        width: modelData.active ? 26 : 18
                        height: width
                        scale: behind ? 0.8 : 1
                        opacity: Crypto.stale ? 0.4 : behind ? 0.65 : 1

                        CryptoCoinIcon {
                            anchors.fill: parent
                            coin: planet.modelData
                            size: parent.width
                        }
                        Reticle {
                            anchors.fill: parent
                            anchors.margins: -6
                            visible: planet.modelData.active
                            reach: 7
                            color: system.beam
                        }
                        PixelText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: parent.bottom
                            anchors.topMargin: planet.modelData.active ? 9 : 4
                            pixelSize: 1
                            text: planet.modelData.symbol
                            color: Crypto.toneOf(planet.modelData.change_24h, system.skin.dim)
                        }
                    }
                }
            }

            PixelText {
                x: 15
                y: 15
                text: Crypto.active?.name ?? Crypto.symbol
                color: system.skin.sky
                shade: system.skin.skyShade
            }
            PixelText {
                anchors.right: parent.right
                anchors.rightMargin: 15
                y: 15
                text: Crypto.stale ? Lang.tr("Offline") : system.skin.word("crypto", Lang.tr("24 h"))
                color: system.skin.skyDim
                shade: system.skin.skyShade
            }

            Item {
                id: reading
                x: 15
                y: sky.height + 6
                width: parent.width - 30
                height: 42

                PixelText {
                    id: value
                    pixelSize: 5
                    text: Crypto.loading ? "" : system.headline.value
                    color: Crypto.stale ? system.skin.skyDim : system.skin.sky
                }
                PixelText {
                    x: value.width + 9
                    y: 24
                    visible: !Crypto.loading
                    text: system.headline.unit
                    color: system.skin.sky
                }
                PixelText {
                    anchors.right: parent.right
                    y: 11
                    pixelSize: 3
                    text: Crypto.percent.replace("\u2212", "-")
                    color: Style.trendColor(Crypto.trend)
                }
            }

            CryptoSparkline {
                id: signal
                x: 15
                y: reading.y + reading.height + 10
                width: parent.width - 30
                height: 52
                stepped: true
                series: Crypto.series
                stroke: system.beam
            }

            CryptoPlates {
                id: plates
                x: 12
                y: signal.y + signal.height + 14
                width: parent.width - 24
            }
        }
    }
}
