import { screen } from '@testing-library/react';
import { render } from 'test/test-utils';
import React from 'react';
import { Branding } from './Branding';
import { mockThemeContext } from '@grafana/ui';
import { createTheme } from '@grafana/data';

describe('Branding component', () => {
    let restore: () => void;

    beforeEach(() => {
        restore = mockThemeContext(createTheme());
    });

    afterEach(() => {
        if (restore) {
            restore();
        }
    });

    it('should have the correct AppTitle', () => {
        expect(Branding.AppTitle).toBe('Optimaxx');
    });

    it('should have the correct LoginTitle', () => {
        expect(Branding.LoginTitle).toBe('Welcome IIoT - Dashboard');
    });

    it('should render LoginLogo correctly', () => {
        render(<Branding.LoginLogo />);
        const img = screen.getByRole('img');
        expect(img).toBeInTheDocument();
        expect(img).toHaveAttribute('alt', 'Optimaxx');
    });

    it('should render MenuLogo correctly', () => {
        render(<Branding.MenuLogo />);
        const img = screen.getByRole('img');
        expect(img).toBeInTheDocument();
        expect(img).toHaveAttribute('alt', 'Optimaxx');
    });
});
