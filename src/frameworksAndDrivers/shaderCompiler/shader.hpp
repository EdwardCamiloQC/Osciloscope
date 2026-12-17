/** \file shader.hpp
    \author Edward Camilo
    \version v2.0.0
    \date December 2026
 */
#ifndef _SHADERS_H_
    #define _SHADERS_H_

    #include <string>
    #include "domain/VAOs/vaoObject.hpp"

    /** \namespace DRV_FRAMW
     */
    namespace DRV_FRAMW{
        /** \class ProgramShader
         */
        class ProgramShader{
            //====================
            // ATTRIBUTES
            //====================
            public:
                static unsigned int shaderProgramId;
            private:
                static unsigned int vertex, fragment;

            //====================
            // METHODS
            //====================
            public:
                /** \brief Create program shader.
                    \param pathVertex: Vertex code path.
                    \param pathFragment: Fragment code path.
                 */
                static void create_program_shader(const char* pathVertex, const char* pathFragment);

                /** \brief Create VAO in GPU.
                    \param vaoObject: VaoObject in RAM.
                    \param staticDynamic: false:static, true:dynamic
                 */
                static void create_VAO(DOMN::VaoObject& vaoObject, bool staticDynamic);

                /** \brief Delete VAO in GPU.
                    \param vaoObject: VaoObject in RAM.
                 */
                static void destroy_VAO(DOMN::VaoObject& vaoObject);

                /** \brief Draw VAO
                    \param vaoObject: VaoObject.
                    \param numPoints: Number of points to draw.
                    \param lineWidth: Line width to apply.
                 */
                static void draw_VAO(DOMN::VaoObject& vaoObject, unsigned long numPoints, unsigned int lineWidth);

                /** \brief Update VAO in GPU.
                    \param vaoObject: VaoObject in CPU.
                    \param numPoints: Number of points to update.
                 */
                static void update_VAO(DOMN::VaoObject& vaoObject, unsigned long numPoints);
            private:
                /** \brief Compile shader.
                    \param shaderPath: Shader path.
                    \param moduleType:
                    \return
                 */
                static unsigned int compile_shader(const std::string& shaderPath, unsigned int moduleType);

                /** \brief Link the shaders.
                 */
                static void link_shaders();
        };
    }
#endif
