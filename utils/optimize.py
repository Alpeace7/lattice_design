import numpy as np
import at 
from . import at as u_at
from . import optimize_depracated as depracated

import scipy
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


def maxabs(x):
    """ Small helper returning the element with the maximum absolute value. """
    return x[np.argmax(abs(x))]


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

class OptimizationParameters():
    def __init__(self, ring, rho_inv=[], rho_inv_grouped=[], K=[], K_grouped=[], drift='strx203'):

        if K is None: K = deepcopy(rho_inv)
        if K_grouped is None: K_grouped = deepcopy(rho_inv_grouped)
    
        self.drift = drift

        """ Get / set individually """

        self.index_rho_inv = get_index(ring, rho_inv)
        self.index_K       = get_index(ring, K)
        

        """ Get / set as a group, keeping the field profile """
        self.groups_rho_inv = []
        self.shape_rho_inv = []
        for fam in rho_inv_grouped:
            index = get_index(ring, [fam])
            if len(index) == 0: raise ValueError(f"No elements with name {fam} in ring.")
            self.groups_rho_inv.append(index)

            _rho_inv = np.array([e.BendingAngle/e.Length for e in ring[index]])
            self.shape_rho_inv.append(_rho_inv / maxabs(_rho_inv))

        self.groups_K = []
        self.shape_K = []
        for fam in K_grouped:
            index = get_index(ring, [fam])
            if len(index) == 0: raise ValueError(f"No elements with name {fam} in ring.")
            self.groups_K.append(index)

            _K = np.array([e.K for e in ring[index]])
            self.shape_K.append(_K / maxabs(_K))

        self.n_rho_inv         = len(self.index_rho_inv)
        self.n_K               = len(self.index_K)
        self.n_rho_inv_grouped = len(self.groups_rho_inv)
        self.n_K_grouped       = len(self.groups_K)


def set_x(ring, x, parameters):
    """ New-style ParameterIndex """

    # Unpack
    L               = x[0]
    i = 1
    rho_inv         = x[i:i + parameters.n_rho_inv]
    i += parameters.n_rho_inv
    K               = x[i:i + parameters.n_K]
    i += parameters.n_K
    rho_inv_grouped = x[i:i + parameters.n_rho_inv_grouped]
    i += parameters.n_rho_inv_grouped
    K_grouped       = x[i:i + parameters.n_K_grouped]

    for e in ring[parameters.drift]: e.Length = L
    for i, e in enumerate(ring[parameters.index_rho_inv]): e.BendingAngle = e.Length * rho_inv[i]
    for i, e in enumerate(ring[parameters.index_K]): e.K = K[i]

    for i in range(parameters.n_rho_inv_grouped):
        for j, e in enumerate(ring[parameters.groups_rho_inv[i]]):
            e.BendingAngle = e.Length * rho_inv_grouped[i] * parameters.shape_rho_inv[i][j]

    for i in range(parameters.n_K_grouped):
        for j, e in enumerate(ring[parameters.groups_K[i]]): 
            e.K = K_grouped[i] * parameters.shape_K[i][j]


def get_x(ring, parameters):
    L = ring[parameters.drift][0].Length

    rho_inv = [ring[i].BendingAngle/ring[i].Length for i in parameters.index_rho_inv]
    K       = [ring[i].K                           for i in parameters.index_K]

    rho_inv_grouped = []
    for index in parameters.groups_rho_inv:
        rho_inv_maxabs = maxabs(np.array([e.BendingAngle/e.Length for e in ring[index]]))
        rho_inv_grouped.append(rho_inv_maxabs)

    K_grouped = []
    for index in parameters.groups_K:
        K_maxabs = maxabs(np.array([e.K for e in ring[index]]))
        K_grouped.append(K_maxabs)

    return np.array([L] + rho_inv + K + rho_inv_grouped + K_grouped)


def get_bounds(ring, parameters, **family_bounds):
    """Build optimizer bounds for the OptimizationParameters variables.

    Family overrides use (rho_min, rho_max, K_min, K_max).
    """
    bounds = [(None, None)] * (
        1 + parameters.n_rho_inv + parameters.n_K
        + parameters.n_rho_inv_grouped + parameters.n_K_grouped
    )

    # Drift length (mostly for numerical stability)
    bounds[0] = (0.9*ring[parameters.drift][0].Length, 1.1*ring[parameters.drift][0].Length)

    # Individually varied rho_inv
    for i, index in enumerate(parameters.index_rho_inv, start=1):
        fam_name = ring[index].FamName
        for family, (rho_min, rho_max, _, _) in family_bounds.items():
            if family in fam_name:
                bounds[i] = (rho_min, rho_max)
                break

    # Individually varied K
    k_offset = 1 + parameters.n_rho_inv
    for i, index in enumerate(parameters.index_K, start=k_offset):
        fam_name = ring[index].FamName
        for family, (_, _, k_min, k_max) in family_bounds.items():
            if family in fam_name:
                bounds[i] = (k_min, k_max)
                break

    # Grouped rho_inv
    rho_group_offset = 1 + parameters.n_rho_inv + parameters.n_K
    for i, index in enumerate(parameters.groups_rho_inv, start=rho_group_offset):
        fam_name = ring[index[0]].FamName
        for family, (rho_min, rho_max, _, _) in family_bounds.items():
            if family in fam_name:
                bounds[i] = (rho_min, rho_max)
                break

    # Grouped K
    K_group_offset = rho_group_offset + parameters.n_rho_inv_grouped
    for i, index in enumerate(parameters.groups_K, start=K_group_offset):
        fam_name = ring[index[0]].FamName
        for family, (_, _, k_min, k_max) in family_bounds.items():
            if family in fam_name:
                bounds[i] = (k_min, k_max)
                break

    return bounds


def normalized_photon_emittance(x, ring, parameters, invalid=1e4):
    """ 
    Calculates the average photon emittance of each beamline over their full photon energy range, normalized by the diffraction limit. 
    If the lattice is unstable, returns invalid + max(Mx.trace(), My.trace()) to guide the optimization towards a stable lattice. 
    Use x=None to get the current value. 
    """
    if x is not None:
        set_x(ring, x, parameters)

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

def emittance(x, ring, parameters, invalid=1e4):
    """ 
        Calculates the horizontal emittance. 
        If the lattice is unstable, returns invalid + max(Mx.trace(), My.trace()) to guide the optimization towards a stable lattice. 
        Use x=None to get the current value. 
    """
    # Set fields
    if x is not None:
        set_x(ring, x, parameters)

    try:
        emittance = 1e12 * ring.radiation_parameters().emittances[0]
    except:
        # The lattice is unstable, guide it towards traces of the transfer matrix below 2 
        M = at.find_m44(ring)[0]
        Mx = M[:2, :2]
        My = M[2:, 2:]
        return invalid + max(Mx.trace(), My.trace())

    return emittance


def ID_constraints(ring, parameters, lb=0, ub=0):
    """Constrain ID geometry and dispersion values."""
    def values(x):
        set_x(ring, x, parameters)

        geometry = ring.get_geometry(at.End)[0]
        x_end = geometry.x[0] - u_at.geometry.x[0]
        theta_UC = geometry.angle[0] - u_at.geometry.angle[0]

        elemdata = at.linopt2(ring, at.All, orbit=np.zeros(6))[2]
        D0, Dp0 = elemdata.dispersion[0, 0:2]

        return np.array([x_end, theta_UC, D0, Dp0])

    return NonlinearConstraint(values, lb=lb, ub=ub)


def geometric_constraints(ring, parameters, lb=0, ub=0):
    """Constrain geometry."""
    def values(x):
        set_x(ring, x, parameters)

        geometry = ring.get_geometry(at.End)[0]
        x_end = geometry.x[0] - u_at.geometry.x[0]
        theta_UC = geometry.angle[0] - u_at.geometry.angle[0]

        return np.array([x_end, theta_UC])

    return NonlinearConstraint(values, lb=lb, ub=ub)


def dispersion_constraints(ring, parameters, lb=0, ub=0):
    """Constrain dispersion in the straigts."""
    def values(x):
        set_x(ring, x, parameters)

        elemdata = at.linopt2(ring, at.All, orbit=np.zeros(6))[2]
        D0, Dp0 = elemdata.dispersion[0, 0:2]

        return np.array([D0, Dp0])

    return NonlinearConstraint(values, lb=lb, ub=ub)


def stability_constraints(ring, parameters, lb=-2, ub=2):
    """Keep the ring stable. """
    def values(x):
        set_x(ring, x, parameters)

        M = at.find_m44(ring)[0]
        Mx = M[:2, :2]
        My = M[2:, 2:]

        return np.array([Mx.trace(), My.trace()])

    return NonlinearConstraint(values, lb=lb, ub=ub, keep_feasible=True)

def tune_constraints(ring, parameters, lb=-np.inf, ub=np.inf):
    """Constrain the full-ring tunes."""
    def values(x):
        set_x(ring, x, parameters)
        elemdata = at.linopt2(ring, at.All, orbit=np.zeros(6))[2]
        return 20 * elemdata.mu[-1] / (2 * np.pi)

    return NonlinearConstraint(values, lb=lb, ub=ub)


def UC_constraints(ring, parameters, lb=[0.399, 0.099], ub=[0.401, 0.101]):
    """Constrain the phase advances for each unit cell."""
    index_UC = ring.get_uint32_index('UCborder')
    
    def values(x):
        set_x(ring, x, parameters)
        elemdata = at.linopt2(ring, index_UC, orbit=np.zeros(6))[2]
        return np.diff(elemdata.mu, axis=0).flatten() / (2 * np.pi)

    return NonlinearConstraint(values, lb=np.tile(lb, 5), ub=np.tile(ub, 5))

def mcf_constraints(ring, parameters, lb=-np.inf, ub=np.inf):
    """
    Constrain the linear momentum compaction factor. 
    Internally scaled by a factor 1e5 for numerical stability.
    """

    def values(x):
        set_x(ring, x, parameters)
        return 1e5*ring.get_mcf()

    return NonlinearConstraint(values, lb=1e5*lb, ub=1e5*ub)

def D1_constraints(ring, parameters, lb=-np.inf, ub=np.inf):
    """Constrain the total D1 bending angle in degrees."""

    def D1_angle(x):
        set_x(ring, x, parameters)
        return np.degrees(sum(e.BendingAngle for e in ring if e.FamName.startswith('D1_'))) / 2

    x0 = get_x(ring, parameters)
    A = scipy.optimize._numdiff.approx_derivative(D1_angle, x0).reshape(1, -1)
    set_x(ring, x0, parameters)  # Restore original lattice

    return LinearConstraint(A, lb=lb, ub=ub)