import { useEffect, useState } from "react";
import type { SSOUser } from "@/lib/auth.schema";

// Mock SSO user data for development. This MUST NOT be used in production.
const mockSSOUser: SSOUser = {
    attributes: {
        firstName: "Ensemble",
        lastName: "Test",
        fullName: "Ensemble Test",
        adsId: "ensemble",
        guid: "@fca9376056149663519865855188315",
        employeeId: "8229989",
        email: "ensemble.tester-test@aexp.com",
    },
    groups: ["SSO_ENSEMBLE_E1"],
};

export function useAuthBlueSSO() {
    const [user, setUser] = useState<SSOUser | null>(null);

    useEffect(() => {
        const isDev = process.env.NODE_ENV === "development";

        // In non-development environments we do not provide a mock user.
        if (!isDev) {
            return;
        }

        // Simulate SSO callback delay for the mock user in development only.
        const timer = setTimeout(() => {
            setUser(mockSSOUser);
        }, 10);

        return () => clearTimeout(timer);
    }, []);

    return user;
}


