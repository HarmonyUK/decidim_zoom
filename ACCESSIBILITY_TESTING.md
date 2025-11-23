# Decidim Zoom Integration - Accessibility Testing Guide

## Automated Testing Tools

### 1. Browser DevTools
- **Chrome DevTools Lighthouse**
  - Open DevTools (F12)
  - Go to Lighthouse tab
  - Check "Accessibility" category
  - Run audit
  
- **Firefox Accessibility Inspector**
  - Open DevTools (F12)
  - Go to Accessibility tab
  - Check for issues

### 2. Browser Extensions
- **axe DevTools** (Chrome/Firefox)
- **WAVE** (Web Accessibility Evaluation Tool)
- **Accessibility Insights**

### 3. Color Contrast Checkers
- WebAIM Contrast Checker
- Colour Contrast Analyser (CCA)
- Check all text against backgrounds for 4.5:1 ratio

## Manual Testing Procedures

### Keyboard Navigation Test
1. **Tab through all interactive elements**
   - Join button should be first
   - Leave button (when visible) should be accessible
   - All buttons should have visible focus indicators
   - Focus order should be logical

2. **Activate buttons with keyboard**
   - Press Enter or Space on Join button
   - Verify meeting loads
   - Press Enter or Space on Leave button
   - Verify return to initial state

3. **Test focus management**
   - After joining, focus should move to Leave button
   - After leaving, focus should return to Join button
   - Error messages should receive focus

4. **Check for keyboard traps**
   - Ensure you can tab out of all sections
   - Verify no infinite tab loops

### Screen Reader Testing

#### NVDA (Windows) - Free
1. Download from nvaccess.org
2. Start NVDA (Ctrl+Alt+N)
3. Navigate to meeting page
4. Test the following:
   - Status banner announces correctly
   - Buttons have clear labels
   - State changes are announced
   - Error messages are read
   - Instructions are available

#### JAWS (Windows) - Commercial
1. Similar procedure to NVDA
2. Test all interactive elements
3. Verify announcements

#### VoiceOver (Mac/iOS) - Built-in
**Desktop (Mac):**
- Enable: Cmd+F5
- Navigate: Control+Option+Arrow keys
- Activate: Control+Option+Space

**Mobile (iOS):**
- Enable: Settings > Accessibility > VoiceOver
- Navigate: Swipe right/left
- Activate: Double tap

#### TalkBack (Android) - Built-in
- Enable: Settings > Accessibility > TalkBack
- Navigate: Swipe right/left
- Activate: Double tap

### Testing Checklist

#### Visual Testing
- [ ] All text has sufficient color contrast (4.5:1 minimum)
- [ ] Focus indicators are clearly visible
- [ ] Status indicators use both color and text
- [ ] Error messages are clearly visible
- [ ] Layout works at 200% zoom
- [ ] Works in high contrast mode

#### Keyboard Testing
- [ ] All functions available via keyboard
- [ ] Logical tab order
- [ ] Visible focus indicators
- [ ] No keyboard traps
- [ ] Enter/Space activate buttons
- [ ] Focus management works correctly

#### Screen Reader Testing
- [ ] Status changes announced
- [ ] Button labels are descriptive
- [ ] Loading states announced
- [ ] Error messages announced
- [ ] Instructions available
- [ ] Region labels helpful

#### Responsive Testing
- [ ] Mobile keyboard navigation works
- [ ] Touch targets minimum 44x44px
- [ ] Works at different zoom levels
- [ ] Works in portrait and landscape

#### Motion/Animation
- [ ] Respects prefers-reduced-motion
- [ ] No autoplaying audio
- [ ] Animations can be paused

## WCAG 2.1 AA Success Criteria

### Level A (Must Pass)
- [x] 1.1.1 Non-text Content
- [x] 2.1.1 Keyboard
- [x] 2.1.2 No Keyboard Trap
- [x] 3.2.2 On Input
- [x] 4.1.2 Name, Role, Value

### Level AA (Must Pass)
- [x] 1.4.3 Contrast (Minimum)
- [x] 2.4.7 Focus Visible
- [x] 4.1.3 Status Messages

## Common Issues to Watch For

1. **Focus not visible**
   - Ensure outline is visible on all interactive elements
   
2. **Poor color contrast**
   - Check status text colors
   - Check error message colors
   
3. **Missing ARIA labels**
   - All buttons should have descriptive labels
   - Regions should be labeled
   
4. **State changes not announced**
   - Use aria-live for dynamic changes
   - Announce loading states
   
5. **Keyboard traps**
   - User should always be able to tab out
   
6. **Poor focus management**
   - Focus should move logically after state changes

## Testing with Real Users

If possible, test with users who:
- Use screen readers regularly
- Navigate primarily by keyboard
- Have low vision
- Use voice control

## Resources

- [WCAG 2.1 Guidelines](https://www.w3.org/WAI/WCAG21/quickref/)
- [WebAIM Resources](https://webaim.org/)
- [A11y Project Checklist](https://www.a11yproject.com/checklist/)
- [MDN Accessibility](https://developer.mozilla.org/en-US/docs/Web/Accessibility)
