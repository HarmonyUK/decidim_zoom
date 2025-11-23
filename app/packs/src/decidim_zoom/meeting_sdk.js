import ZoomMtgEmbedded from "@zoom/meetingsdk/embedded";

const initZoom = async () => {
  console.log('🚀 Initializing Zoom SDK...');

  const zoomContainer = document.getElementById('zoom-meeting-container');
  if (!zoomContainer) {
    console.error('❌ Zoom container not found!');
    return;
  }

  const meetingData = JSON.parse(zoomContainer.dataset.meeting || '{}');
  const sdkKey = zoomContainer.dataset.zoomSdkKey;

  console.log('📋 Meeting Data:', meetingData);
  console.log('🔑 SDK Key:', sdkKey ? '✓ Present' : '✗ Missing');

  if (!meetingData.meetingNumber || !sdkKey) {
    console.error('❌ Missing required data: meetingNumber or SDK key');
    showError('Missing meeting configuration. Please refresh and try again.');
    return;
  }

  try {
    // Create the client instance
    const client = ZoomMtgEmbedded.createClient();

    // Initialize the client
    await client.init({
      zoomAppRoot: zoomContainer,
      language: 'en-US',
      patchJsMedia: true,
      leaveUrl: window.location.href
    });

    console.log('✅ SDK Initialized');
    setupJoinButton(client, meetingData);
    setupLeaveButton(client);
  } catch (error) {
    console.error('❌ Error initializing SDK:', error);
    showError(`Error initializing meeting: ${extractErrorMessage(error)}`);
  }
};

function setupJoinButton(client, meetingData) {
  const joinButton = document.getElementById('zoom-join-button');
  if (!joinButton) return;

  joinButton.addEventListener('click', async () => {
    console.log('🟢 Join button clicked');
    
    // Update button state with aria-disabled for accessibility
    joinButton.disabled = true;
    joinButton.setAttribute('aria-disabled', 'true');
    joinButton.textContent = 'Joining...';
    
    // Announce to screen readers
    announceToScreenReader('Joining meeting, please wait...');

    try {
      // Get signature from backend
      const response = await fetch(`/meetings/${meetingData.id}/signature`);
      if (!response.ok) throw new Error(`HTTP ${response.status}`);
      const { signature } = await response.json();

      console.log('🔐 Signature received');

      // Join the meeting
      await client.join({
        signature: signature,
        meetingNumber: meetingData.meetingNumber,
        password: meetingData.password,
        userName: meetingData.userName,
        userEmail: meetingData.userEmail
      });

      console.log('✅ Successfully joined meeting');
      
      // Update UI and announce success
      announceToScreenReader('Successfully joined meeting');
      document.getElementById('zoom-join-button').style.display = 'none';
      
      const leaveButton = document.getElementById('zoom-leave-button');
      leaveButton.style.display = 'block';
      
      // Set focus to leave button for keyboard users
      setTimeout(() => leaveButton.focus(), 100);
      
    } catch (error) {
      console.error('❌ Error in join flow:', error);
      const errorMessage = `Error joining meeting: ${extractErrorMessage(error)}`;
      showError(errorMessage);
      announceToScreenReader(errorMessage);
      resetJoinButton(joinButton);
    }
  });
}

function setupLeaveButton(client) {
  const leaveButton = document.getElementById('zoom-leave-button');
  if (!leaveButton) return;

  leaveButton.addEventListener('click', async () => {
    console.log('🔴 Leave button clicked');
    
    // Update button state
    leaveButton.disabled = true;
    leaveButton.setAttribute('aria-disabled', 'true');
    announceToScreenReader('Leaving meeting...');
    
    try {
      await client.leaveMeeting();
      console.log('✅ Left meeting');
      
      // Update UI
      announceToScreenReader('Left meeting successfully');
      leaveButton.style.display = 'none';
      
      const joinButton = document.getElementById('zoom-join-button');
      joinButton.style.display = 'block';
      
      // Reset join button state
      joinButton.disabled = false;
      joinButton.removeAttribute('aria-disabled');
      
      // Set focus back to join button for keyboard users
      setTimeout(() => joinButton.focus(), 100);
      
    } catch (error) {
      console.error('❌ Error leaving:', error);
      const errorMessage = `Error leaving meeting: ${extractErrorMessage(error)}`;
      showError(errorMessage);
      announceToScreenReader(errorMessage);
      
      // Re-enable button
      leaveButton.disabled = false;
      leaveButton.removeAttribute('aria-disabled');
    }
  });
}

function resetJoinButton(button) {
  button.disabled = false;
  button.removeAttribute('aria-disabled');
  button.textContent = 'Join Meeting';
  // Return focus to button for keyboard users
  setTimeout(() => button.focus(), 100);
}

/**
 * Extract a meaningful error message from various error types
 * Handles: Error objects, strings, objects with error/message properties, etc.
 */
function extractErrorMessage(error) {
  // If it's already a string, return it
  if (typeof error === 'string') {
    return error;
  }

  // If it's an Error object with a message
  if (error instanceof Error && error.message) {
    return error.message;
  }

  // Try common error object properties
  if (error && typeof error === 'object') {
    // Try error.message
    if (error.message && typeof error.message === 'string') {
      return error.message;
    }
    
    // Try error.error (some APIs use this)
    if (error.error && typeof error.error === 'string') {
      return error.error;
    }
    
    // Try error.reason (Zoom SDK sometimes uses this)
    if (error.reason && typeof error.reason === 'string') {
      return error.reason;
    }
    
    // Try error.errorMessage
    if (error.errorMessage && typeof error.errorMessage === 'string') {
      return error.errorMessage;
    }
    
    // Try to stringify the error object
    try {
      const stringified = JSON.stringify(error);
      if (stringified && stringified !== '{}') {
        return stringified;
      }
    } catch (e) {
      // JSON.stringify failed, continue
    }
  }

  // If we still don't have a message, return a generic one
  return 'An unexpected error occurred. Please try again.';
}

function showError(message) {
  const errorDiv = document.getElementById('zoom-error');
  if (errorDiv) {
    errorDiv.textContent = message || 'An error occurred. Please try again.';
    errorDiv.style.display = 'block';
    // Set focus to error for screen readers
    errorDiv.setAttribute('tabindex', '-1');
    errorDiv.focus();
  }
}

/**
 * Announce message to screen readers using aria-live region
 */
function announceToScreenReader(message) {
  // Create or use existing announcement region
  let announcer = document.getElementById('zoom-announcer');
  if (!announcer) {
    announcer = document.createElement('div');
    announcer.id = 'zoom-announcer';
    announcer.className = 'sr-only';
    announcer.setAttribute('aria-live', 'polite');
    announcer.setAttribute('aria-atomic', 'true');
    document.body.appendChild(announcer);
  }
  
  // Clear and set new message
  announcer.textContent = '';
  setTimeout(() => {
    announcer.textContent = message;
  }, 100);
}

// Handle both cases: if DOM is already loaded or needs to wait
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initZoom);
} else {
  initZoom();
}
