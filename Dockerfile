FROM ubuntu:22.04

ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8
ENV DEBIAN_FRONTEND=noninteractive
ENV ROS_DOMAIN_ID=0
ENV ROS_VERSION=2
ENV ROS_DISTRO=humble
ENV ROS_PYTHON_VERSION=3

# 기본 유틸 + 로케일
RUN apt-get update && apt-get install -y \
    locales software-properties-common curl lsb-release gnupg2 wget git sudo \
    python3-pip python3-venv \
    && locale-gen en_US en_US.UTF-8 \
    && update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 \
    && add-apt-repository universe \
    && apt-get update

# ROS2 repo
RUN curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
    -o /usr/share/keyrings/ros-archive-keyring.gpg \
 && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(lsb_release -cs) main" \
    | tee /etc/apt/sources.list.d/ros2.list > /dev/null

# ROS2 + dev + rosdep + C++ tooling + RViz/Gazebo용 X/GL
RUN apt-get update && apt-get install -y \
    ros-humble-desktop \
    ros-humble-gazebo-ros-pkgs \
    ros-humble-gazebo-ros2-control \
    ros-dev-tools \
    python3-colcon-common-extensions \
    python3-rosdep \
    build-essential cmake ninja-build pkg-config gdb \
    tmux vim \
    mesa-utils libgl1-mesa-dri libgl1 \
    libxext6 libxrender1 libxtst6 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# 🔥 PX4/ROS 툴체인에서 자주 깨지는 파이썬 패키지 버전 고정
# - colcon-core: setuptools<80 요구
# - PX4 requirements: empy<4 요구
RUN python3 -m pip install --no-cache-dir -U pip wheel \
 && python3 -m pip install --no-cache-dir \
    "setuptools<80" \
    "packaging<24" \
    "empy==3.3.4" \
    pyros-genmsg

# ROS 2 환경 자동 설정
RUN echo "source /opt/ros/${ROS_DISTRO}/setup.bash" >> /root/.bashrc

# rosdep init (컨테이너 이미지 빌드 중 1회)
RUN rosdep init || true

WORKDIR /root/ros2_humble_ws
CMD ["/bin/bash"]

