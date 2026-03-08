/*
 * SPDX-License-Identifier: GPL-3.0-only
 * MuseScore-CLA-applies
 *
 * MuseScore
 * Music Composition & Notation
 *
 * Copyright (C) 2024 MuseScore Limited and others
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License version 3 as
 * published by the Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */
#include "androidaudiodriver.h"

#include <cstring>

#include "translation.h"
#include "log.h"
#include "runtime.h"

using namespace muse;
using namespace muse::audio;

AndroidAudioDriver::AndroidAudioDriver()
{
}

AndroidAudioDriver::~AndroidAudioDriver()
{
    close();
}

void AndroidAudioDriver::init()
{
}

std::string AndroidAudioDriver::name() const
{
    return "OpenSL ES";
}

AudioDeviceID AndroidAudioDriver::defaultDevice() const
{
    return DEFAULT_DEVICE_ID;
}

bool AndroidAudioDriver::open(const Spec& spec, Spec* activeSpec)
{
    IF_ASSERT_FAILED(!spec.deviceId.empty()) {
        return false;
    }

    if (m_opened) {
        close();
    }

    // Create OpenSL ES engine
    SLresult result = slCreateEngine(&m_engineObject, 0, nullptr, 0, nullptr, nullptr);
    if (result != SL_RESULT_SUCCESS) {
        LOGE() << "Failed to create OpenSL ES engine, error: " << result;
        return false;
    }

    result = (*m_engineObject)->Realize(m_engineObject, SL_BOOLEAN_FALSE);
    if (result != SL_RESULT_SUCCESS) {
        LOGE() << "Failed to realize engine, error: " << result;
        close();
        return false;
    }

    result = (*m_engineObject)->GetInterface(m_engineObject, SL_IID_ENGINE, &m_engine);
    if (result != SL_RESULT_SUCCESS) {
        LOGE() << "Failed to get engine interface, error: " << result;
        close();
        return false;
    }

    // Create output mix
    result = (*m_engine)->CreateOutputMix(m_engine, &m_outputMixObject, 0, nullptr, nullptr);
    if (result != SL_RESULT_SUCCESS) {
        LOGE() << "Failed to create output mix, error: " << result;
        close();
        return false;
    }

    result = (*m_outputMixObject)->Realize(m_outputMixObject, SL_BOOLEAN_FALSE);
    if (result != SL_RESULT_SUCCESS) {
        LOGE() << "Failed to realize output mix, error: " << result;
        close();
        return false;
    }

    // Configure audio source (buffer queue)
    SLDataLocator_AndroidSimpleBufferQueue locBufQ = {
        SL_DATALOCATOR_ANDROIDSIMPLEBUFFERQUEUE, 2
    };

    SLDataFormat_PCM formatPcm = {
        SL_DATAFORMAT_PCM,
        static_cast<SLuint32>(spec.output.audioChannelCount),
        static_cast<SLuint32>(spec.output.sampleRate * 1000), // OpenSL uses millihertz
        SL_PCMSAMPLEFORMAT_FIXED_32,
        SL_PCMSAMPLEFORMAT_FIXED_32,
        (spec.output.audioChannelCount == 2)
            ? (SL_SPEAKER_FRONT_LEFT | SL_SPEAKER_FRONT_RIGHT)
            : SL_SPEAKER_FRONT_CENTER,
        SL_BYTEORDER_LITTLEENDIAN
    };

    SLDataSource audioSrc = { &locBufQ, &formatPcm };

    // Configure audio sink
    SLDataLocator_OutputMix locOutMix = { SL_DATALOCATOR_OUTPUTMIX, m_outputMixObject };
    SLDataSink audioSnk = { &locOutMix, nullptr };

    // Create audio player
    const SLInterfaceID ids[] = { SL_IID_BUFFERQUEUE };
    const SLboolean req[] = { SL_BOOLEAN_TRUE };

    result = (*m_engine)->CreateAudioPlayer(m_engine, &m_playerObject, &audioSrc, &audioSnk, 1, ids, req);
    if (result != SL_RESULT_SUCCESS) {
        LOGE() << "Failed to create audio player, error: " << result;
        close();
        return false;
    }

    result = (*m_playerObject)->Realize(m_playerObject, SL_BOOLEAN_FALSE);
    if (result != SL_RESULT_SUCCESS) {
        LOGE() << "Failed to realize audio player, error: " << result;
        close();
        return false;
    }

    result = (*m_playerObject)->GetInterface(m_playerObject, SL_IID_PLAY, &m_player);
    if (result != SL_RESULT_SUCCESS) {
        LOGE() << "Failed to get play interface, error: " << result;
        close();
        return false;
    }

    result = (*m_playerObject)->GetInterface(m_playerObject, SL_IID_BUFFERQUEUE, &m_bufferQueue);
    if (result != SL_RESULT_SUCCESS) {
        LOGE() << "Failed to get buffer queue interface, error: " << result;
        close();
        return false;
    }

    // Set up callback
    result = (*m_bufferQueue)->RegisterCallback(m_bufferQueue, bufferQueueCallback, this);
    if (result != SL_RESULT_SUCCESS) {
        LOGE() << "Failed to register buffer queue callback, error: " << result;
        close();
        return false;
    }

    // Allocate buffers (double buffering)
    m_bufferSizeInBytes = spec.output.samplesPerChannel * spec.output.audioChannelCount * sizeof(float);
    m_buffer[0] = new float[spec.output.samplesPerChannel * spec.output.audioChannelCount];
    m_buffer[1] = new float[spec.output.samplesPerChannel * spec.output.audioChannelCount];
    m_currentBuffer = 0;

    std::memset(m_buffer[0], 0, m_bufferSizeInBytes);
    std::memset(m_buffer[1], 0, m_bufferSizeInBytes);

    // Store active spec
    m_activeSpec = spec;
    m_opened = true;

    if (activeSpec) {
        *activeSpec = m_activeSpec;
    }

    m_activeSpecChanged.send(m_activeSpec);

    // Enqueue initial buffer and start playback
    (*m_bufferQueue)->Enqueue(m_bufferQueue, m_buffer[m_currentBuffer], m_bufferSizeInBytes);

    result = (*m_player)->SetPlayState(m_player, SL_PLAYSTATE_PLAYING);
    if (result != SL_RESULT_SUCCESS) {
        LOGE() << "Failed to start playback, error: " << result;
        close();
        return false;
    }

    LOGI() << "Android audio opened with bufferSize " << spec.output.samplesPerChannel
           << ", sampleRate " << spec.output.sampleRate
           << ", channels " << spec.output.audioChannelCount;

    return true;
}

void AndroidAudioDriver::close()
{
    if (m_playerObject) {
        if (m_player) {
            (*m_player)->SetPlayState(m_player, SL_PLAYSTATE_STOPPED);
        }
        (*m_playerObject)->Destroy(m_playerObject);
        m_playerObject = nullptr;
        m_player = nullptr;
        m_bufferQueue = nullptr;
    }

    if (m_outputMixObject) {
        (*m_outputMixObject)->Destroy(m_outputMixObject);
        m_outputMixObject = nullptr;
    }

    if (m_engineObject) {
        (*m_engineObject)->Destroy(m_engineObject);
        m_engineObject = nullptr;
        m_engine = nullptr;
    }

    delete[] m_buffer[0];
    delete[] m_buffer[1];
    m_buffer[0] = nullptr;
    m_buffer[1] = nullptr;

    m_opened = false;
}

bool AndroidAudioDriver::isOpened() const
{
    return m_opened;
}

const AndroidAudioDriver::Spec& AndroidAudioDriver::activeSpec() const
{
    return m_activeSpec;
}

async::Channel<IAudioDriver::Spec> AndroidAudioDriver::activeSpecChanged() const
{
    return m_activeSpecChanged;
}

AudioDeviceList AndroidAudioDriver::availableOutputDevices() const
{
    AudioDeviceList devices;
    devices.push_back({ DEFAULT_DEVICE_ID, muse::trc("audio", "System default") });
    return devices;
}

async::Notification AndroidAudioDriver::availableOutputDevicesChanged() const
{
    return m_availableOutputDevicesChanged;
}

std::vector<samples_t> AndroidAudioDriver::availableOutputDeviceBufferSizes() const
{
    std::vector<samples_t> result;
    samples_t n = MAXIMUM_BUFFER_SIZE;
    while (n >= MINIMUM_BUFFER_SIZE) {
        result.push_back(n);
        n /= 2;
    }
    std::sort(result.begin(), result.end());
    return result;
}

std::vector<sample_rate_t> AndroidAudioDriver::availableOutputDeviceSampleRates() const
{
    return {
        44100,
        48000,
    };
}

void AndroidAudioDriver::bufferQueueCallback(SLAndroidSimpleBufferQueueItf bq, void* context)
{
    auto* driver = static_cast<AndroidAudioDriver*>(context);
    driver->processBuffer();
}

void AndroidAudioDriver::processBuffer()
{
    if (!m_opened || !m_activeSpec.callback) {
        return;
    }

    // Switch to the next buffer
    m_currentBuffer = 1 - m_currentBuffer;

    // Fill the buffer via callback
    uint8_t* stream = reinterpret_cast<uint8_t*>(m_buffer[m_currentBuffer]);
    m_activeSpec.callback(stream, m_bufferSizeInBytes);

    // Enqueue the filled buffer
    (*m_bufferQueue)->Enqueue(m_bufferQueue, m_buffer[m_currentBuffer], m_bufferSizeInBytes);
}
