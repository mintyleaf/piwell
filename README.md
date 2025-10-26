# Well

## Installation
1. install deps   
```
# install ffmpeg and any text editor
sudo apt install ffmpeg vim
```
2. clone this repository   
3. launch `well.sh`   

## Configuration
see well.sh for available configuration options   

### Impulse responses
you can replace existing symlink for the current reverb impulse response   
(LexiconPCM90_Halls/VOC_deep_verb.WAV is set by default)   
```
rm impulse_response.wav
ln -s LexiconPCM90_Halls/VOC_deep_verb.WAV impulse_response.wav
```
