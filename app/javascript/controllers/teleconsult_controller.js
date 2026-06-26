import { Controller } from "@hotwired/stimulus"
import consumer from "channels/consumer"

// Drives a 1:1 WebRTC teleconsultation call.
//
// Media flows peer-to-peer; this controller only exchanges signaling
// (SDP + ICE) over an ActionCable channel. The doctor is the "initiator"
// (creates the offer) and the patient is the polite peer (answers, and yields
// on glare). Falls back to audio-only when no/blocked camera is available and
// surfaces connection state for low-bandwidth situations.
export default class extends Controller {
  static targets = [
    "remoteVideo", "localVideo", "status", "errorPanel", "errorMessage",
    "micButton", "cameraButton", "audioOnlyButton", "placeholder"
  ]
  static values = {
    roomToken: String,
    initiator: Boolean,
    returnUrl: String
  }

  connect() {
    this.peerId = (crypto.randomUUID && crypto.randomUUID()) || String(Math.random())
    this.makingOffer = false
    this.audioOnly = false
    this.closed = false
    this.iceServers = [{ urls: "stun:stun.l.google.com:19302" }]

    this.start()
  }

  disconnect() {
    this.hangUp({ notifyPeer: true })
  }

  async start() {
    try {
      await this.acquireMedia({ video: true, audio: true })
    } catch (err) {
      // Retry audio-only before giving up — covers "no camera" and
      // camera-in-use errors so the consult can still happen by voice.
      if (!this.audioOnly && this.isMediaError(err)) {
        try {
          this.audioOnly = true
          await this.acquireMedia({ video: false, audio: true })
          this.markAudioOnly()
        } catch (audioErr) {
          return this.showPermissionError(audioErr)
        }
      } else {
        return this.showPermissionError(err)
      }
    }

    this.createPeerConnection()
    this.subscribe()
  }

  async acquireMedia(constraints) {
    this.localStream = await navigator.mediaDevices.getUserMedia(constraints)
    if (this.hasLocalVideoTarget) {
      this.localVideoTarget.srcObject = this.localStream
    }
  }

  createPeerConnection() {
    this.pc = new RTCPeerConnection({ iceServers: this.iceServers })

    this.localStream.getTracks().forEach((track) => {
      this.pc.addTrack(track, this.localStream)
    })

    this.pc.ontrack = (event) => {
      if (this.hasRemoteVideoTarget) {
        this.remoteVideoTarget.srcObject = event.streams[0]
      }
      if (this.hasPlaceholderTarget) {
        this.placeholderTarget.classList.add("hidden")
      }
    }

    this.pc.onicecandidate = (event) => {
      if (event.candidate) {
        this.signal("ice_candidate", { candidate: event.candidate })
      }
    }

    this.pc.onnegotiationneeded = async () => {
      // Only the initiator drives offers; the callee answers.
      if (!this.initiatorValue) return
      await this.makeOffer()
    }

    this.pc.oniceconnectionstatechange = () => {
      const state = this.pc.iceConnectionState
      if (state === "connected" || state === "completed") {
        this.setStatus("Connected", "ok")
      } else if (state === "checking") {
        this.setStatus("Connecting…", "pending")
      } else if (state === "disconnected") {
        this.setStatus("Connection unstable — trying to reconnect…", "warn")
      } else if (state === "failed") {
        this.setStatus("Connection lost. Check your network.", "error")
        this.tryIceRestart()
      }
    }
  }

  subscribe() {
    this.setStatus("Waiting for the other participant…", "pending")

    this.subscription = consumer.subscriptions.create(
      { channel: "TeleconsultationChannel", room_token: this.roomTokenValue },
      {
        connected: () => this.signal("ready", {}),
        rejected: () => this.setStatus("You can't join this consultation.", "error"),
        received: (data) => this.onSignal(data)
      }
    )
  }

  async onSignal(data) {
    if (!data || data.from === this.peerId) return // ignore our own echo

    switch (data.type) {
      case "ready":
        await this.onReady()
        break
      case "offer":
        await this.onOffer(data)
        break
      case "answer":
        await this.onAnswer(data)
        break
      case "ice_candidate":
        await this.onRemoteCandidate(data)
        break
      case "bye":
        this.onPeerLeft()
        break
    }
  }

  async onReady() {
    if (this.initiatorValue) {
      // Peer just appeared — (re)start negotiation if idle.
      if (this.pc && this.pc.signalingState === "stable") {
        await this.makeOffer()
      }
    } else {
      // Tell a late-joining initiator that we're already here.
      this.signal("ready", {})
    }
  }

  async makeOffer() {
    if (!this.pc || this.makingOffer) return
    try {
      this.makingOffer = true
      const offer = await this.pc.createOffer()
      await this.pc.setLocalDescription(offer)
      this.signal("offer", { sdp: this.pc.localDescription })
    } catch (err) {
      console.error("[teleconsult] offer failed", err)
    } finally {
      this.makingOffer = false
    }
  }

  async onOffer(data) {
    if (!this.pc) return
    const offerCollision = this.makingOffer || this.pc.signalingState !== "stable"
    // Polite peer (callee) yields on glare; impolite peer ignores.
    if (offerCollision && this.initiatorValue) return

    if (offerCollision) {
      await Promise.all([
        this.pc.setLocalDescription({ type: "rollback" }).catch(() => {}),
        this.pc.setRemoteDescription(new RTCSessionDescription(data.sdp))
      ])
    } else {
      await this.pc.setRemoteDescription(new RTCSessionDescription(data.sdp))
    }

    const answer = await this.pc.createAnswer()
    await this.pc.setLocalDescription(answer)
    this.signal("answer", { sdp: this.pc.localDescription })
  }

  async onAnswer(data) {
    if (!this.pc) return
    if (this.pc.signalingState !== "have-local-offer") return
    await this.pc.setRemoteDescription(new RTCSessionDescription(data.sdp))
  }

  async onRemoteCandidate(data) {
    if (!this.pc || !data.candidate) return
    try {
      await this.pc.addIceCandidate(new RTCIceCandidate(data.candidate))
    } catch (err) {
      console.error("[teleconsult] addIceCandidate failed", err)
    }
  }

  onPeerLeft() {
    if (this.hasRemoteVideoTarget) this.remoteVideoTarget.srcObject = null
    if (this.hasPlaceholderTarget) this.placeholderTarget.classList.remove("hidden")
    this.setStatus("The other participant left the call.", "warn")
  }

  async tryIceRestart() {
    if (!this.initiatorValue || !this.pc || this.closed) return
    try {
      const offer = await this.pc.createOffer({ iceRestart: true })
      await this.pc.setLocalDescription(offer)
      this.signal("offer", { sdp: this.pc.localDescription })
    } catch (err) {
      console.error("[teleconsult] ICE restart failed", err)
    }
  }

  // --- Controls --------------------------------------------------------------

  toggleMic(event) {
    const enabled = this.toggleTrack("audio")
    this.setPressed(event.currentTarget, !enabled)
    this.setButtonLabel(this.micButtonTarget, enabled ? "Mute" : "Unmute")
  }

  toggleCamera(event) {
    if (this.audioOnly) return
    const enabled = this.toggleTrack("video")
    this.setPressed(event.currentTarget, !enabled)
    this.setButtonLabel(this.cameraButtonTarget, enabled ? "Stop video" : "Start video")
  }

  // Drop the video track entirely (low-bandwidth / privacy) and renegotiate.
  async switchToAudioOnly() {
    if (this.audioOnly || !this.localStream) return
    this.audioOnly = true

    this.localStream.getVideoTracks().forEach((track) => {
      track.stop()
      this.localStream.removeTrack(track)
      const sender = this.pc && this.pc.getSenders().find((s) => s.track === track)
      if (sender) this.pc.removeTrack(sender)
    })

    this.markAudioOnly()
    if (this.initiatorValue) await this.makeOffer()
  }

  toggleTrack(kind) {
    if (!this.localStream) return false
    const tracks = kind === "audio"
      ? this.localStream.getAudioTracks()
      : this.localStream.getVideoTracks()
    if (tracks.length === 0) return false
    const enabled = !tracks[0].enabled
    tracks.forEach((t) => { t.enabled = enabled })
    return enabled
  }

  endCall() {
    this.hangUp({ notifyPeer: true })
    if (this.returnUrlValue) {
      window.location.href = this.returnUrlValue
    }
  }

  hangUp({ notifyPeer } = { notifyPeer: false }) {
    if (this.closed) return
    this.closed = true

    if (notifyPeer && this.subscription) {
      try { this.subscription.perform("bye", { from: this.peerId }) } catch (_) {}
    }
    if (this.subscription) {
      consumer.subscriptions.remove(this.subscription)
      this.subscription = null
    }
    if (this.pc) {
      this.pc.close()
      this.pc = null
    }
    if (this.localStream) {
      this.localStream.getTracks().forEach((t) => t.stop())
      this.localStream = null
    }
  }

  // --- Signaling helper ------------------------------------------------------

  signal(type, payload) {
    if (!this.subscription) return
    this.subscription.perform(type, { ...payload, from: this.peerId })
  }

  // --- UI helpers ------------------------------------------------------------

  setStatus(text, level) {
    if (!this.hasStatusTarget) return
    this.statusTarget.textContent = text
    const colors = {
      ok: "bg-green-500/90",
      pending: "bg-yellow-500/90",
      warn: "bg-orange-500/90",
      error: "bg-red-500/90"
    }
    this.statusTarget.className =
      `${colors[level] || "bg-gray-700/90"} text-white text-sm font-medium px-4 py-2 rounded-full shadow`
  }

  markAudioOnly() {
    this.setStatus("Audio-only mode", "warn")
    if (this.hasCameraButtonTarget) this.cameraButtonTarget.disabled = true
    if (this.hasAudioOnlyButtonTarget) this.audioOnlyButtonTarget.disabled = true
    if (this.hasPlaceholderTarget) this.placeholderTarget.classList.remove("hidden")
  }

  showPermissionError(err) {
    console.error("[teleconsult] media error", err)
    if (this.hasErrorPanelTarget) this.errorPanelTarget.classList.remove("hidden")
    if (this.hasErrorMessageTarget) {
      this.errorMessageTarget.textContent = this.mediaErrorMessage(err)
    }
    this.setStatus("Camera/microphone unavailable", "error")
  }

  mediaErrorMessage(err) {
    if (err && err.name === "NotAllowedError") {
      return "Camera/microphone access was blocked. Allow access in your browser and reload."
    }
    if (err && err.name === "NotFoundError") {
      return "No camera or microphone was found on this device."
    }
    return "We couldn't access your camera or microphone. Check your device and permissions."
  }

  isMediaError(err) {
    return err && ["NotFoundError", "NotReadableError", "OverconstrainedError"].includes(err.name)
  }

  setPressed(button, pressed) {
    if (!button) return
    button.classList.toggle("bg-red-600", pressed)
    button.classList.toggle("hover:bg-red-700", pressed)
    button.classList.toggle("bg-gray-700", !pressed)
    button.classList.toggle("hover:bg-gray-600", !pressed)
  }

  setButtonLabel(button, label) {
    if (!button) return
    const span = button.querySelector("[data-label]")
    if (span) span.textContent = label
  }
}
