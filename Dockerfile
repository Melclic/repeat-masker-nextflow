FROM ubuntu:resolute

ENV DEBIAN_FRONTEND=noninteractive
ENV TERM=xterm

RUN apt-get -qq update --fix-missing

RUN apt-get -qq install -y \
  cpanminus \
  bioperl \
  #bioperl-run \
  wget \
  gcc \
  g++ \
  make \
  zlib1g-dev \
  libgomp1 \
  perl \
  python3-h5py \
  libfile-which-perl \
  libtext-soundex-perl \
  libjson-perl liburi-perl libwww-perl \
  libdevel-size-perl \
  aptitude && aptitude install -y ~pstandard ~prequired \
  curl wget \
  vim nano \
  procps strace \
  libpam-systemd- \
  python3-setuptools \
  python3-numpy \
  python3-six 

WORKDIR /opt

RUN wget https://github.com/Benson-Genomics-Lab/TRF/archive/v4.09.1.tar.gz \
    && tar -x -f v4.09.1.tar.gz \
    && cd TRF-4.09.1 \
    && mkdir build && cd build \
    && ../configure && make && cp ./src/trf /opt/trf \
    && cd .. && rm -r build

RUN wget http://www.repeatmasker.org/RepeatMasker/RepeatMasker-4.2.1.tar.gz \
  && tar -zxvf RepeatMasker-4.2.1.tar.gz \
  && rm RepeatMasker-4.2.1.tar.gz

# Extract RMBlast
RUN cd /opt \
    && mkdir rmblast \
    && wget http://www.repeatmasker.org/rmblast/rmblast-2.14.1+-x64-linux.tar.gz \
    && tar --strip-components=1 -x -f rmblast-2.14.1+-x64-linux.tar.gz -C rmblast \
    && rm rmblast-2.14.1+-x64-linux.tar.gz

COPY ./bin/configure /opt/RepeatMasker/configure
COPY ./bin/RepeatMaskerConfig.pm /opt/RepeatMasker/RepeatMaskerConfig.pm

RUN wget https://github.com/Dfam-consortium/FamDB/archive/refs/tags/2.0.5.tar.gz \ 
    && tar -x -f 2.0.5.tar.gz \
    && cd FamDB-2.0.5 \
    && cd .. \
    && rm 2.0.5.tar.gz \
    && ln -s /opt/FamDB-2.0.5 /opt/RepeatMasker/Libraries/famdb

WORKDIR /usr/local/RepeatMasker/Libraries/famdb
RUN wget https://www.dfam.org/releases/Dfam_3.9/families/FamDB/dfam39_full.7.h5.gz \
	&&  gunzip dfam39_full.7.h5.gz     #  && rm -f  dfam39_full.7.h5.gz 

ENV PATH=/opt/:/opt/RepeatMasker/:/usr/bin/:$PATH

WORKDIR /work

COPY ./bin/getLineage.pl .
COPY ./bin/restoreFastaDefline.pl .
COPY ./bin/seqCleaner.pl .
COPY ./bin/updateDefline.pl .
COPY ./bin/updateGff.pl .