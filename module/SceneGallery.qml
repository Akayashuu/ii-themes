import QtQuick

Loader {
    id: root
    required property string name
    required property var vitals
    readonly property var scenes: ({
        sea: seaScene,
        space: spaceScene,
        campfire: campfireScene,
        city: cityScene,
        matrix: matrixScene,
        claude: claudeScene,
        gpt: gptScene,
        mistral: mistralScene,
        gemini: geminiScene,
        grok: grokScene,
        llama: llamaScene,
        deepseek: deepseekScene,
        france: franceScene,
        bretagne: bretagneScene,
        japan: japanScene,
        noel: noelScene,
        tux: tuxScene,
        tetris: tetrisScene,
        snake: snakeScene,
        invaders: invadersScene,
        pong: pongScene,
        rainbow: rainbowScene,
        dvd: dvdScene
    })

    sourceComponent: scenes[name] ?? seaScene

    Component {
        id: seaScene
        SeaScene { vitals: root.vitals }
    }

    Component {
        id: spaceScene
        SpaceScene { vitals: root.vitals }
    }

    Component {
        id: campfireScene
        CampfireScene { vitals: root.vitals }
    }

    Component {
        id: cityScene
        CityScene { vitals: root.vitals }
    }

    Component {
        id: matrixScene
        MatrixScene { vitals: root.vitals }
    }

    Component {
        id: claudeScene
        ClaudeScene { vitals: root.vitals }
    }

    Component {
        id: gptScene
        GptScene { vitals: root.vitals }
    }

    Component {
        id: mistralScene
        MistralScene { vitals: root.vitals }
    }

    Component {
        id: geminiScene
        GeminiScene { vitals: root.vitals }
    }

    Component {
        id: grokScene
        GrokScene { vitals: root.vitals }
    }

    Component {
        id: llamaScene
        LlamaScene { vitals: root.vitals }
    }

    Component {
        id: deepseekScene
        DeepseekScene { vitals: root.vitals }
    }

    Component {
        id: franceScene
        FranceScene { vitals: root.vitals }
    }

    Component {
        id: bretagneScene
        BretagneScene { vitals: root.vitals }
    }

    Component {
        id: japanScene
        JapanScene { vitals: root.vitals }
    }

    Component {
        id: noelScene
        NoelScene { vitals: root.vitals }
    }

    Component {
        id: tuxScene
        TuxScene { vitals: root.vitals }
    }

    Component {
        id: tetrisScene
        TetrisScene { vitals: root.vitals }
    }

    Component {
        id: snakeScene
        SnakeScene { vitals: root.vitals }
    }

    Component {
        id: invadersScene
        InvadersScene { vitals: root.vitals }
    }

    Component {
        id: pongScene
        PongScene { vitals: root.vitals }
    }

    Component {
        id: rainbowScene
        RainbowScene { vitals: root.vitals }
    }

    Component {
        id: dvdScene
        DvdScene { vitals: root.vitals }
    }
}
