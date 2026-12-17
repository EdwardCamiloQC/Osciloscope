#ifndef _ROUTES_H_
    #define _ROUTES_H_

    #ifndef RESOURCE_PATH
        #define RESOURCE_PATH "resources/"
    #endif

    const std::string shaderPathVertex = std::string(RESOURCE_PATH) + "shaders/core/v3_0_0/vertex.vs";
    const std::string shaderPathVertexES = std::string(RESOURCE_PATH) + "shaders/es/v1_0_0/vertex.vs";

    const std::string shaderPathFragment = std::string(RESOURCE_PATH) + "shaders/core/v3_0_0/fragment.fs";
    const std::string shaderPathFragmentES = std::string(RESOURCE_PATH) + "shaders/es/v1_0_0/fragment.fs";

    const std::string cssPathWindow = std::string(RESOURCE_PATH) + "styles/window.css";
    const std::string cssPathGlArea = std::string(RESOURCE_PATH) + "styles/glArea.css";
    const std::string cssPathConsole = std::string(RESOURCE_PATH) + "styles/console.css";
    const std::string cssPathButtons = std::string(RESOURCE_PATH) + "styles/buttons.css";
    const std::string cssPathCheckButtons = std::string(RESOURCE_PATH) + "styles/checkButtons.css";
    const std::string cssPathLabels = std::string(RESOURCE_PATH) + "styles/labels.css";
    const std::string cssPathSpinButtons = std::string(RESOURCE_PATH) + "styles/spinButtons.css";
    const std::string cssPathDrops = std::string(RESOURCE_PATH) + "styles/drops.css";
#endif
