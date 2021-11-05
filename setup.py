import os
import pathlib
import setuptools
from setuptools import setup, Extension
from setuptools.command.build_ext import build_ext

class CMakeExtension(Extension):
    def __init__(self, name):
        super().__init__(name, sources=[])

class build_ext_cmake(build_ext):
    def run(self):
        for ext in self.extensions:
            self.build(ext)
        super().run()
    
    def build(self, ext):
        pwd = pathlib.Path().absolute()
        bwd = pathlib.Path(self.build_temp)
        ewd = pathlib.Path(self.get_ext_fullpath(ext.name))
        lib = os.path.join(bwd.absolute(), 'lib', '*python*.so*')
        bwd.mkdir(parents=True, exist_ok=True)
        ewd.mkdir(parents=True, exist_ok=True)
        
        config = 'Debug' if self.debug else 'Release'
        cmake_args = [
            '-DVERSION_INFO=' + self.distribution.get_version(),
            '-DCMAKE_BUILD_TYPE=' + config
            ]
        build_args = [
            '--config', config,
            '--', '-j4'
            ]

        os.chdir(str(bwd))
        self.spawn(['cmake', str(pwd)] + cmake_args)
        self.spawn(['cmake', '--build', '.'] + build_args)
        os.chdir(str(pwd))
        os.system('cp %s %s' % (lib, ewd.parent.absolute()))

setup(
    name='pylcs',
    version='0.0.5',
    author='Wensheng Chen/WHQ/Wistron',
    author_email='wensheng_chen@wistron.com',
    description='Drop repeat package with GPU acceleration built from cuda-c',
    url='https://gitlab.devpack.cc/Wensheng_Chen/liblcs',
    ext_modules=[CMakeExtension('liblcs')],
    cmdclass={'build_ext': build_ext_cmake},
)

