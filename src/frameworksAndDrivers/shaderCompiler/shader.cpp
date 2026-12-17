extern "C"{
    #include <epoxy/gl.h>
}
#include <fstream>
#include <sstream>
#include <iostream>
#include <vector>
#include "frameworksAndDrivers/shaderCompiler/shader.hpp"

using namespace DRV_FRAMW;

//==================================================
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// STATIC ATTRIBUTES
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//==================================================
unsigned int ProgramShader::shaderProgramId = 0u;
unsigned int ProgramShader::vertex = 0u;
unsigned int ProgramShader::fragment = 0u;

//==================================================
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// PUBLIC METHODS
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//==================================================
void ProgramShader::create_program_shader(const char* vertexPath, const char* fragmentPath){
    vertex = compile_shader(vertexPath, GL_VERTEX_SHADER);
    fragment = compile_shader(fragmentPath, GL_FRAGMENT_SHADER);

    if(vertex && fragment){
        link_shaders();
    }

    if(vertex){
        glDeleteShader(vertex);
        vertex = 0;
    }
    
    if(fragment){
        glDeleteShader(fragment);
        fragment = 0;
    }
}

void ProgramShader::create_VAO(DOMN::VaoObject& vaoObject, bool staticDynamic){
    #if defined(_GLSL_3_30_)
        if(vaoObject.get_vao()) //VAO ya existe
            return;
    
        glGenVertexArrays(1, &vaoObject.get_vao());
    #endif

    if(vaoObject.get_vertex_ind() != 0){
        return;
    }

    if(vaoObject.get_elements_pt() == nullptr){
        glGenBuffers(2, &vaoObject.get_vertex_ind());
    }else{
        glGenBuffers(3, &vaoObject.get_vertex_ind());
    }

    #if defined(_GLSL_3_30_)
        glBindVertexArray(vaoObject.get_vao());
    #endif

    glBindBuffer(GL_ARRAY_BUFFER, vaoObject.get_vertex_ind());
    glBufferData(GL_ARRAY_BUFFER, 2*vaoObject.get_numOfPoints()*sizeof(float), vaoObject.get_vertices_pt(), staticDynamic ? GL_DYNAMIC_DRAW : GL_STATIC_DRAW);
    #if defined(_GLSL_3_30_)
        glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 2*sizeof(float), (void*)0);
        glEnableVertexAttribArray(0);
    #endif

    glBindBuffer(GL_ARRAY_BUFFER, vaoObject.get_color_ind());
    glBufferData(GL_ARRAY_BUFFER, 3*vaoObject.get_numOfPoints()*sizeof(float), vaoObject.get_color_pt(), GL_STATIC_DRAW);
    #if defined(_GLSL_3_30_)
        glVertexAttribPointer(1, 3, GL_FLOAT, GL_FALSE, 3*sizeof(float), (void*)0);
        glEnableVertexAttribArray(1);
    #endif

    if(vaoObject.get_elements_pt() != nullptr){
        glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, vaoObject.get_elements_ind());
        #if defined(_GLSL_3_30_)
            glBufferData(GL_ELEMENT_ARRAY_BUFFER, vaoObject.get_numOfInd()*sizeof(unsigned int), vaoObject.get_elements_pt(), GL_STATIC_DRAW);
        #elif defined(_GLSL_1_00_)
            glBufferData(GL_ELEMENT_ARRAY_BUFFER, vaoObject.get_numOfInd()*sizeof(GLushort), vaoObject.get_elements_pt(), GL_STATIC_DRAW);
        #endif
    }

    glBindBuffer(GL_ARRAY_BUFFER, 0);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, 0);
    #if defined(_GLSL_3_30_)
        glBindVertexArray(0);
    #endif

    GLenum error = glGetError();
    if(error != GL_NO_ERROR){
        std::cerr << "Error al crear el VAO: " << error << std::endl;
    }
}

void ProgramShader::destroy_VAO(DOMN::VaoObject& vaoObject){
    #if defined(_GLSL_3_30_)
        if(vaoObject.get_vao()){
            glDeleteVertexArrays(1, &vaoObject.get_vao());
            vaoObject.get_vao() = 0;
        }
    #endif

    if(vaoObject.get_vertex_ind() != 0){
        if(vaoObject.get_elements_pt() != nullptr){
            glDeleteBuffers(3, &vaoObject.get_vertex_ind());
            vaoObject.get_vertex_ind() = 0;
            vaoObject.get_color_ind() = 0;
            vaoObject.get_elements_ind() = 0;
        }else{
            glDeleteBuffers(2, &vaoObject.get_vertex_ind());
            vaoObject.get_vertex_ind() = 0;
            vaoObject.get_color_ind() = 0;
        }
    }

    GLenum error = glGetError();
    if(error != GL_NO_ERROR){
        std::cerr << "Error al destruir VAO: " << error << std::endl;
    }
}

void ProgramShader::draw_VAO(DOMN::VaoObject& vaoObject, unsigned long numPoints, unsigned int lineWidth){
    #if defined(_GLSL_3_30_)
        if(!vaoObject.get_vao()) //No hay VAO
            return;
    #endif

    if(vaoObject.get_vertex_ind() == 0) //No hay VBO
        return;
    
    if(numPoints > vaoObject.get_numOfPoints())
        numPoints = vaoObject.get_numOfPoints();

    glLineWidth(lineWidth);

    #if defined(_GLSL_3_30_)
        glBindVertexArray(vaoObject.get_vao());

        if(vaoObject.get_elements_pt() == nullptr){
            if(lineWidth == 1)
                glDrawArrays(GL_LINES, 0, numPoints);
            if(lineWidth == 2)
                glDrawArrays(GL_LINE_STRIP, 0, numPoints);
        }else{
            glDrawElements(GL_LINES, vaoObject.get_numOfInd(), GL_UNSIGNED_INT, 0);
        }

        glBindVertexArray(0);
    #elif defined(_GLSL_1_00_)
        glBindBuffer(GL_ARRAY_BUFFER, vaoObject.get_vertex_ind());
        glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 2*sizeof(float), nullptr);
        glEnableVertexAttribArray(0);

        glBindBuffer(GL_ARRAY_BUFFER, vaoObject.get_color_ind());
        glVertexAttribPointer(1, 3, GL_FLOAT, GL_FALSE, 3*sizeof(float), nullptr);
        glEnableVertexAttribArray(1);

        if(vaoObject.get_elements_pt() == nullptr){
            if(lineWidth == 1)
                glDrawArrays(GL_LINES, 0, numPoints);
            if(lineWidth == 2)
                glDrawArrays(GL_LINE_STRIP, 0, numPoints);
        }else{
            glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, vaoObject.get_elements_ind());
            glDrawElements(GL_LINES, vaoObject.get_numOfInd(), GL_UNSIGNED_SHORT, nullptr);
        }

        glBindBuffer(GL_ARRAY_BUFFER, 0);
        glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, 0);

        glDisableVertexAttribArray(0);
        glDisableVertexAttribArray(1);
    #endif

    GLenum error = glGetError();
    if(error != GL_NO_ERROR){
        std::cerr << "Error al dibujar VAO: " << error << std::endl;
    }
}

void ProgramShader::update_VAO(DOMN::VaoObject& vaoObject, unsigned long numPoints){
    #if defined(_GLSL_3_30_)
        if(!vaoObject.get_vao()) //No hay VAO
            return;
    #endif

    if(vaoObject.get_vertex_ind() == 0) //No hay VBO
        return;
    
    if(numPoints > vaoObject.get_numOfPoints())
        numPoints = vaoObject.get_numOfPoints(); 

    #if defined(_GLSL_3_30_)
        glBindVertexArray(vaoObject.get_vao());
    #endif

    glBindBuffer(GL_ARRAY_BUFFER, vaoObject.get_vertex_ind());
    glBufferSubData(GL_ARRAY_BUFFER, 0, 2*numPoints*sizeof(float), vaoObject.get_vertices_pt());

    glBindBuffer(GL_ARRAY_BUFFER, 0);

    #if defined(_GLSL_3_30_)
        glBindVertexArray(0);
    #endif

    GLenum error = glGetError();
    if(error != GL_NO_ERROR){
        std::cerr << "Error al actualizar VAO: " << error << std::endl;
    }
}

//==================================================
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// PRIVATE METHODS
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//==================================================
unsigned int ProgramShader::compile_shader(const std::string& shaderPath, unsigned int moduleType){
    std::ifstream file(shaderPath, std::ios::binary);

    if(!file.is_open()){
        std::cerr << "No se pudo abrir el archivo: " << shaderPath << std::endl;
        return 0;
    }

    std::stringstream bufferedLines;
    bufferedLines << file.rdbuf();

    std::string shaderSource = bufferedLines.str();

    if(shaderSource.empty()){
        std::cerr << "Archivo Shader está vacio: " << shaderPath << std::endl;
        return 0;
    }

    const char* shaderSrc = shaderSource.c_str();

    GLuint shaderModule = glCreateShader(moduleType);

    if(shaderModule == 0){
        std::cerr << "glCreateShader falló\n";
        return 0;
    }

    glShaderSource(shaderModule, 1, &shaderSrc, nullptr);
    glCompileShader(shaderModule);

    GLint success = GL_FALSE;
    glGetShaderiv(shaderModule, GL_COMPILE_STATUS, &success);

    if(success != GL_TRUE){
        GLint logLength = 0;
        glGetShaderiv(shaderModule, GL_INFO_LOG_LENGTH, &logLength);

        std::vector<GLchar> infoLog(logLength > 0 ? logLength : 1);
        glGetShaderInfoLog(shaderModule, static_cast<GLsizei>(infoLog.size()), nullptr, infoLog.data());

        std::cerr << "ERROR de copilación del shader: "
            << shaderPath << "\n"
            << infoLog.data() << std::endl;

        glDeleteShader(shaderModule);

        return 0;
    }

    return shaderModule;
}

void ProgramShader::link_shaders(){
    shaderProgramId = glCreateProgram();
    if(shaderProgramId == 0){
        std::cerr << "glCreateProgram falló\n";
        return;
    }

    glAttachShader(shaderProgramId, vertex);
    glAttachShader(shaderProgramId, fragment);

    #if defined(_GLSL_1_00_)
        glBindAttribLocation(shaderProgramId, 0, "position");
        glBindAttribLocation(shaderProgramId, 1, "color");
    #endif

    glLinkProgram(shaderProgramId);

    GLint success = GL_FALSE;
    glGetProgramiv(shaderProgramId, GL_LINK_STATUS, &success);
    if(success != GL_TRUE){
        GLint logLength = 0;
        glGetProgramiv(shaderProgramId, GL_INFO_LOG_LENGTH, &logLength);

        std::vector<GLchar> infoLog(logLength > 0 ? logLength : 1);
        glGetProgramInfoLog(shaderProgramId, static_cast<GLsizei>(infoLog.size()), nullptr, infoLog.data());

        std::cerr << "ERROR al linkar shaders\n" << infoLog.data() << std::endl;

        glDeleteProgram(shaderProgramId);
        shaderProgramId = 0;
    }
}
