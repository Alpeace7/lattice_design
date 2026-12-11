import numpy as np
import at 
from . import at as u_at

from scipy.optimize import LinearConstraint, NonlinearConstraint
from IPython.display import clear_output


""" Constants mainly used for the weighted photon emittance """
R3_IDs = {
    'SoftiMAX': {'energy range': (  275,  2500), 'ID length': 4}, 
    'Veritas':  {'energy range': (  275,  1500), 'ID length': 4}, 
    'HIPPIE':   {'energy range': (  250,  2200), 'ID length': 4}, 
    
    'DanMAX':   {'energy range': (15000, 35000), 'ID length': 3}, 
    'ForMAX':   {'energy range': ( 8000, 25000), 'ID length': 3}, 
    'MicroMAX': {'energy range': ( 5000, 20000), 'ID length': 3}, 

    'BioMAX':   {'energy range': ( 5000, 25000), 'ID length': 2}, 
    'NanoMAX':  {'energy range': ( 6000, 28000), 'ID length': 2}, 
    'CoSAXS':   {'energy range': ( 4000, 20000), 'ID length': 2}, 
    'Balder':   {'energy range': ( 2400, 40000), 'ID length': 2}, 
}

energies = []
L_ID = []
for beamline in R3_IDs.values():
    energies.append(np.max(beamline['energy range']))
    energies.append(np.mean(beamline['energy range']))
    energies.append(np.min(beamline['energy range']))
    L_ID.extend(3*[beamline['ID length']])
L_ID= np.array(L_ID)
wavelengths_ID = 1e-9 * 1240 / np.array(energies)

def callback(intermediate_result):
    clear_output(wait=True)
    print('Running...')
    print(intermediate_result)

def get_index(ring, names):
    """Return unique lattice indices for elements whose FamName is in names."""
    names = set(names)
    indices = []

    for i, element in enumerate(ring):
        if element.FamName not in names:
            continue

        # Skip repeated references to the same underlying element.
        if any(element is ring[j] for j in indices):
            continue

        indices.append(i)

    return np.asarray(indices, dtype=np.uint32)


def set_x(ring, x, index_rho, index_K):
    # Unpack
    L = x[0]
    rho_inv = x[1:len(index_rho)+1]
    K = x[len(index_rho)+1:]

    for e in ring['strx203']: e.Length = L
    for i, e in enumerate(ring[index_rho]): e.BendingAngle = e.Length * rho_inv[i]
    for i, e in enumerate(ring[index_K]): e.K = K[i]


def get_x(ring, index_rho, index_K):
    L = ring['strx203'][0].Length

    rho_inv = [ring[i].BendingAngle/ring[i].Length for i in index_rho]
    K       = [ring[i].K                           for i in index_K]

    return np.array([L] + rho_inv + K)

def normalized_photon_emittance(x, ring, index_rho, index_K, invalid=1e4):
    """ 
    Calculates the average photon emittance of each beamline over their full photon energy range, normalized by the diffraction limit. 
    If the lattice is unstable, returns invalid + max(Mx.trace(), My.trace()) to guide the optimization towards a stable lattice. 
    Use x=None to get the current value. 
    """
    if x is not None:
        set_x(ring, x, index_rho, index_K)

    epsilon_y = 8e-12
    try:
        radiation_parameters = ring.radiation_parameters()
        epsilon_x = radiation_parameters.emittances[0]
        sigma_delta = radiation_parameters.sigma_e

        elemdata = ring.linopt2()[0]
        beta_x, beta_y = elemdata.beta
        D, Dp = elemdata.dispersion[0:2]

        epsilon_px = u_at.photon_emittance(epsilon_x, beta_x, D, Dp, sigma_delta, wavelengths_ID, L_ID)
        epsilon_py = u_at.photon_emittance(epsilon_y, beta_y, 0,  0, sigma_delta, wavelengths_ID, L_ID)

        epsilon_p0 = u_at.photon_emittance(0, 1, 0,  0, 0, wavelengths_ID, L_ID) # Diffraction limit
        epsilon_rel =  epsilon_px * epsilon_py / (epsilon_p0**2) # Difference between diffraction limit 

        return epsilon_rel.mean()
    except:
        # The lattice is unstable, guide it towards traces of the transfer matrix below 2 
        M = at.find_m44(ring)[0]
        Mx = M[:2, :2]
        My = M[2:, 2:]
        return invalid + max(Mx.trace(), My.trace())

def emittance(x, ring, index_rho, index_K, invalid=1e4):
    """ 
        Calculates the horizontal emittance. 
        If the lattice is unstable, returns invalid + max(Mx.trace(), My.trace()) to guide the optimization towards a stable lattice. 
        Use x=None to get the current value. 
    """
    # Set fields
    if x is not None:
        set_x(ring, x, index_rho, index_K)

    try:
        emittance = 1e12 * ring.radiation_parameters().emittances[0]
    except:
        # The lattice is unstable, guide it towards traces of the transfer matrix below 2 
        M = at.find_m44(ring)[0]
        Mx = M[:2, :2]
        My = M[2:, 2:]
        return invalid + max(Mx.trace(), My.trace())

    return emittance


def ID_constraints(ring, index_rho, index_K, lb=0, ub=0):
    """Constrain ID geometry and dispersion values."""
    def values(x):
        set_x(ring, x, index_rho, index_K)

        geometry = ring.get_geometry(at.End)[0]
        x_end = geometry.x[0] - u_at.geometry.x[0]
        theta_UC = geometry.angle[0] - u_at.geometry.angle[0]

        elemdata = at.linopt2(ring, at.All, orbit=np.zeros(6))[2]
        D0, Dp0 = elemdata.dispersion[0, 0:2]

        return np.array([x_end, theta_UC, D0, Dp0])

    return NonlinearConstraint(values, lb=lb, ub=ub)


def geometric_constraints(ring, index_rho, index_K, lb=0, ub=0):
    """Constrain geometry."""
    def values(x):
        set_x(ring, x, index_rho, index_K)

        geometry = ring.get_geometry(at.End)[0]
        x_end = geometry.x[0] - u_at.geometry.x[0]
        theta_UC = geometry.angle[0] - u_at.geometry.angle[0]

        return np.array([x_end, theta_UC])

    return NonlinearConstraint(values, lb=lb, ub=ub)


def dispersion_constraints(ring, index_rho, index_K, lb=0, ub=0):
    """Constrain dispersion in the straigts."""
    def values(x):
        set_x(ring, x, index_rho, index_K)

        elemdata = at.linopt2(ring, at.All, orbit=np.zeros(6))[2]
        D0, Dp0 = elemdata.dispersion[0, 0:2]

        return np.array([D0, Dp0])

    return NonlinearConstraint(values, lb=lb, ub=ub)


def stability_constraints(ring, index_rho, index_K, lb=-2, ub=2):
    """Keep the ring stable. """
    def values(x):
        set_x(ring, x, index_rho, index_K)

        M = at.find_m44(ring)[0]
        Mx = M[:2, :2]
        My = M[2:, 2:]

        return np.array([Mx.trace(), My.trace()])

    return NonlinearConstraint(values, lb=lb, ub=ub, keep_feasible=True)

def tune_constraints(ring, index_rho, index_K, lb=-np.inf, ub=np.inf):
    """Constrain the full-ring tunes."""
    def values(x):
        set_x(ring, x, index_rho, index_K)
        elemdata = at.linopt2(ring, at.All, orbit=np.zeros(6))[2]
        return 20 * elemdata.mu[-1] / (2 * np.pi)

    return NonlinearConstraint(values, lb=lb, ub=ub)


def UC_constraints(ring, index_rho, index_K, lb=[0.399, 0.099], ub=[0.401, 0.101]):
    """Constrain the phase advances for each unit cell."""
    index_UC = ring.get_uint32_index('UCborder')
    
    def values(x):
        set_x(ring, x, index_rho, index_K)
        elemdata = at.linopt2(ring, index_UC, orbit=np.zeros(6))[2]
        return np.diff(elemdata.mu, axis=0).flatten() / (2 * np.pi)

    return NonlinearConstraint(values, lb=np.tile(lb, 5), ub=np.tile(ub, 5))

def mcf_constraints(ring, index_rho, index_K, lb=-np.inf, ub=np.inf):
    """Constrain the linear momentum compaction factor."""
    def values(x):
        set_x(ring, x, index_rho, index_K)
        return ring.get_mcf()

    return NonlinearConstraint(values, lb=lb, ub=ub)


def D1_constraints(ring, index_rho, index_K, lb=-np.inf, ub=np.inf):
    """Constrain the total D1 bending angle in degrees."""
    A = np.zeros(1 + len(index_rho) + len(index_K))

    for i in range(len(index_rho)):
        e = ring[index_rho[i]]
        if e.FamName.startswith('D1_'):
            A[i+1] = np.degrees(e.Length)
    
    return LinearConstraint(A, lb=lb, ub=ub)

def get_bounds(ring, index_rho, index_K, **family_bounds):
    """Build optimizer bounds for [L, rho_inv..., K...].

    Family overrides use (rho_min, rho_max, K_min, K_max).
    """
    bounds = [(None, None)] * (1 + len(index_rho) + len(index_K))

    for i, index in enumerate(index_rho, start=1):
        fam_name = ring[index].FamName
        for family, (rho_min, rho_max, _, _) in family_bounds.items():
            if family in fam_name:
                bounds[i] = (rho_min, rho_max)
                break

    k_offset = 1 + len(index_rho)
    for i, index in enumerate(index_K, start=k_offset):
        fam_name = ring[index].FamName
        for family, (_, _, k_min, k_max) in family_bounds.items():
            if family in fam_name:
                bounds[i] = (k_min, k_max)
                break

    return bounds